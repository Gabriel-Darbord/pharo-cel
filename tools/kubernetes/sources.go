package main

// policy is a file of the examples, with the objects for each variable: the
// names of objects, or "kind X" for all examples of that kind.
type policy struct {
	file    string
	objects map[string][]string
}

var policies = []policy{
	{"validatingadmissionpolicy/basic-example-policy.yaml", map[string][]string{"object": {"kind Deployment"}}},
	{"validatingadmissionpolicy/policy-with-param.yaml", map[string][]string{
		"object": {"kind Deployment"},
		"params": {"validatingadmissionpolicy/replicalimit-param.yaml", "validatingadmissionpolicy/replicalimit-param-prod.yaml"}}},
	{"access/deployment-replicas-policy.yaml", map[string][]string{
		"object": {"application/deployment.yaml"},
		"params": {"validatingadmissionpolicy/replicalimit-param.yaml", "validatingadmissionpolicy/replicalimit-param-prod.yaml"}}},
	{"access/image-matches-namespace-environment.policy.yaml", map[string][]string{
		"object":          {"application/deployment.yaml", "a staging image", "a test image", "an exempt test image"},
		"namespaceObject": {"admin/namespace-dev.yaml", "a staging namespace"}}},
	{"access/validating-admission-policy-audit-annotation.yaml", map[string][]string{"object": {"kind Deployment"}}},
	{"access/validating-admission-policy-match-conditions.yaml", map[string][]string{
		"object":  {"application/deployment.yaml", "admin/namespace-dev.yaml", "a demo outside of its namespace"},
		"request": {"a request for a lease", "a request of a node", "a request for a role"}}},
	{"access/manifest-admission-control/deny-privileged-policy.yaml", map[string][]string{"object": {"kind Pod"}}},
	{"access/manifest-admission-control/list-format-policy.yaml", map[string][]string{"object": {"kind Pod"}}},
	{"access/manifest-admission-control/vap-min-replicas.yaml", map[string][]string{"object": {"kind Deployment"}}},
	{"access/manifest-admission-control/protect-admission-resources.yaml", map[string][]string{
		"oldObject": {"validatingadmissionpolicy/basic-example-policy.yaml", "a protected policy"}}},
	{"access/manifest-admission-control/default-pod-security-baseline.yaml", map[string][]string{"object": {"kind Namespace", "a system namespace"}}},
	{"service/networking/vap-servicecidr-default.yaml", map[string][]string{
		"object": {"a small range of addresses", "a range that is not allowed", "the default range"}}},
	{"validatingadmissionpolicy/typechecking.yaml", map[string][]string{"object": {"application/deployment.yaml"}}},
}

// example is a rule from a page, with the objects that it is about.
type example struct {
	source string
	rule   string
	cases  []documentedCase
}

// documentedCase says what the page says, as a part of the answer of cel-go,
// or nothing.
type documentedCase struct {
	objects map[string]string
	says    string
}

func self(name string) map[string]string { return map[string]string{"self": name} }

const (
	crdPage   = "docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions.md"
	celPage   = "docs/reference/using-api/cel.md"
	loginPage = "docs/reference/access-authn-authz/authentication.md"
)

// documented has the rules that the pages explain in their text and tables.
var documented = []example{
	{crdPage, "self.minReplicas <= self.replicas", []documentedCase{{self("the spec of my-new-cron-object"), "true"}}},
	{crdPage, "self.replicas <= self.maxReplicas", []documentedCase{{self("the spec of my-new-cron-object"), "false"}}},
	{crdPage, "!(self == 'high' && oldSelf == 'low') && !(self == 'low' && oldSelf == 'high')", []documentedCase{
		{map[string]string{"self": "high", "oldSelf": "low"}, "false"},
		{map[string]string{"self": "medium", "oldSelf": "low"}, "true"}}},
	{crdPage, "self.minReplicas <= self.replicas && self.replicas <= self.maxReplicas", []documentedCase{
		{self("the spec of my-new-cron-object"), "false"}, {self("replicas in order"), "true"}}},
	{crdPage, "'Available' in self.stateCounts", []documentedCase{{self("counts"), "true"}, {self("lists"), ""}}},
	{crdPage, "(size(self.list1) == 0) != (size(self.list2) == 0)", []documentedCase{{self("lists"), "true"}, {self("two lists"), "false"}}},
	{crdPage, "self.envars.filter(e, e.name == 'MY_ENV').all(e, e.value.matches('^[a-zA-Z]*$'))", []documentedCase{
		{self("variables of letters"), "true"}, {self("variables of digits"), "false"}}},
	{crdPage, "has(self.expired) && self.created + self.ttl < self.expired", []documentedCase{{self("created"), ""}}},
	{crdPage, "self.health.startsWith('ok')", []documentedCase{{self("healthy"), "true"}, {self("ill"), "false"}, {self("lists"), ""}}},
	{crdPage, "self.widgets.exists(w, w.key == 'x' && w.foo < 10)", []documentedCase{{self("widgets"), "true"}, {self("large widgets"), "false"}}},
	{crdPage, "type(self) == string ? self == '100%' : self == 1000", []documentedCase{
		{self("100%"), "true"}, {self("1000"), "true"}, {self("high"), "false"}}},
	{crdPage, "self.metadata.name.startsWith(self.prefix)", []documentedCase{{self("prefixed"), "true"}, {self("created"), ""}}},
	{crdPage, "self.set1.all(e, !(e in self.set2))", []documentedCase{{self("disjoint sets"), "true"}, {self("sets with a common element"), "false"}}},
	{crdPage, "size(self.names) == size(self.details) && self.names.all(n, n in self.details)", []documentedCase{
		{self("details for all names"), "true"}, {self("details for another name"), "false"}}},
	{crdPage, "size(self.clusters.filter(c, c.name == self.primary)) == 1", []documentedCase{
		{self("one primary cluster"), "true"}, {self("no primary cluster"), "false"}}},
	{celPage, "self.minReplicas <= self.replicas && self.replicas <= self.maxReplicas", []documentedCase{{self("replicas in order"), "true"}}},
	{loginPage, `claims.hd == "example.com"`, []documentedCase{
		{map[string]string{"claims": "a token without hd"}, "no such key: hd"}, {map[string]string{"claims": "a token with hd"}, "true"}}},
	{loginPage, "claims.exp - claims.nbf <= 86400", []documentedCase{{map[string]string{"claims": "a token without hd"}, ""}}},
	{loginPage, `claims.username + ":external-user"`, []documentedCase{{map[string]string{"claims": "a token with hd"}, "foo:external-user"}}},
	{loginPage, `claims.roles.split(",")`, []documentedCase{{map[string]string{"claims": "a token with hd"}, `"user"`}}},
	{loginPage, "!user.username.startsWith('system:')", []documentedCase{
		{map[string]string{"user": "an external user"}, "true"}, {map[string]string{"user": "a system user"}, "false"}}},
	{loginPage, "user.groups.all(group, !group.startsWith('system:'))", []documentedCase{
		{map[string]string{"user": "an external user"}, "true"}, {map[string]string{"user": "a system user"}, ""}}},
}

// written has the objects that no file of the examples has. The first ones
// are in the text of the pages, the others were written for the rules above.
var written = map[string]string{
	"the spec of my-new-cron-object": "{minReplicas: 0, replicas: 20, maxReplicas: 10}",
	"a token without hd": `{aud: kubernetes, exp: 1703232949, iat: 1701107233, iss: "https://example.com", nbf: 1701107233, roles: "user,admin",
  sub: auth, tenant: 72f988bf-86f1-41af-91ab-2d7cd011db4a, username: foo}`,
	"a token with hd": `{aud: kubernetes, exp: 1703232949, hd: example.com, iat: 1701113101, iss: "https://example.com", nbf: 1701113101,
  roles: "user,admin", sub: auth, tenant: 72f988bf-86f1-41af-91ab-2d7cd011db4a, username: foo}`,
	"an external user": `{username: "foo:external-user", uid: auth, groups: [user, admin]}`,
	"a system user":    `{username: "system:foo", uid: auth, groups: [user, "system:masters"]}`,

	"low": "low", "medium": "medium", "high": "high", "100%": "100%", "1000": "1000",
	"replicas in order":               "{minReplicas: 1, replicas: 3, maxReplicas: 10}",
	"counts":                          "{stateCounts: {Available: 3}}",
	"lists":                           "{list1: [], list2: [1], stateCounts: {Failed: 1}, health: 5}",
	"two lists":                       "{list1: [1], list2: [1]}",
	"variables of letters":            "{envars: [{name: MY_ENV, value: abc}, {name: OTHER, value: '1'}]}",
	"variables of digits":             "{envars: [{name: MY_ENV, value: '123'}]}",
	"created":                         "{created: 100, ttl: 60, expired: 200, metadata: {name: a}}",
	"healthy":                         "{health: ok for now}",
	"ill":                             "{health: not ok}",
	"widgets":                         "{widgets: [{key: y, foo: 1}, {key: x, foo: 9}]}",
	"large widgets":                   "{widgets: [{key: y, foo: 1}, {key: x, foo: 10}]}",
	"prefixed":                        "{prefix: web-, metadata: {name: web-1}}",
	"disjoint sets":                   "{set1: [a, b], set2: [c]}",
	"sets with a common element":      "{set1: [a, b], set2: [b, c]}",
	"details for all names":           "{names: [a, b], details: {a: 1, b: 2}}",
	"details for another name":        "{names: [a, b], details: {a: 1, c: 2}}",
	"one primary cluster":             "{primary: east, clusters: [{name: east}, {name: west}]}",
	"no primary cluster":              "{primary: north, clusters: [{name: east}, {name: west}]}",
	"a staging namespace":             "{kind: Namespace, metadata: {name: next, labels: {environment: staging}}}",
	"a system namespace":              "{kind: Namespace, metadata: {name: kube-system, labels: {pod-security.kubernetes.io/enforce: privileged}}}",
	"a staging image":                 "{metadata: {name: a, labels: {app: a}}, spec: {replicas: 1, template: {spec: {containers: [{name: a, image: staging.example.com/a:1}, {name: b, image: 'busybox:1.28'}]}}}}",
	"a test image":                    "{metadata: {name: a, labels: {app: a}}, spec: {replicas: 1, template: {spec: {containers: [{name: a, image: test.example.com/a:1}]}}}}",
	"an exempt test image":            "{metadata: {name: a, labels: {exempt: 'true'}}, spec: {replicas: 1, template: {spec: {containers: [{name: a, image: test.example.com/a:1}]}}}}",
	"a demo outside of its namespace": "{metadata: {name: my-demo, namespace: default}}",
	"a protected policy":              "{metadata: {name: a, labels: {platform.example.com/protected: 'true'}}}",
	"a request for a lease":           "{resource: {group: coordination.k8s.io, resource: leases}, userInfo: {groups: ['system:authenticated']}}",
	"a request of a node":             "{resource: {group: '', resource: pods}, userInfo: {groups: ['system:nodes']}}",
	"a request for a role":            "{resource: {group: rbac.authorization.k8s.io, resource: roles}, userInfo: {groups: []}}",
	"a small range of addresses":      "{metadata: {name: small}, spec: {cidrs: [10.96.3.0/24, '2001:db8::/112']}}",
	"a range that is not allowed":     "{metadata: {name: large}, spec: {cidrs: [10.96.3.0/24, 10.0.0.0/8]}}",
	"the default range":               "{metadata: {name: kubernetes}, spec: {cidrs: [10.96.0.0/16]}}",
}
