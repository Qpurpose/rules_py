load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load(":defs.bzl", "pprint")

_NL = "\n"

def _normalize_newlines(text):
    return text.replace("\r\n", "\n")

def _normalized_lines(text):
    return _normalize_newlines(text).split("\n")

def _test_pprint_dict(ctx):
    env = unittest.begin(ctx)
    test_dict = {"a": 1, "b": 2}
    expected = _NL.join([
        "{",
        "    \"a\": 1,",
        "    \"b\": 2,",
        "}",
    ])
    asserts.equals(env, _normalized_lines(expected), _normalized_lines(pprint(test_dict)))
    return unittest.end(env)

pprint_dict_test = unittest.make(_test_pprint_dict)

def _test_pprint_list(ctx):
    env = unittest.begin(ctx)
    test_list = [1, "foo", True]
    expected = _NL.join([
        "[",
        "    1,",
        "    \"foo\",",
        "    True,",
        "]",
    ])
    asserts.equals(env, _normalized_lines(expected), _normalized_lines(pprint(test_list)))
    return unittest.end(env)

pprint_list_test = unittest.make(_test_pprint_list)

def _test_pprint_struct(ctx):
    env = unittest.begin(ctx)
    test_struct = struct(a = 1, b = "foo")
    expected = _NL.join([
        "struct(",
        "    a = 1,",
        "    b = \"foo\",",
        ")",
    ])
    asserts.equals(env, _normalized_lines(expected), _normalized_lines(pprint(test_struct)))
    return unittest.end(env)

pprint_struct_test = unittest.make(_test_pprint_struct)

def _test_pprint_nested(ctx):
    env = unittest.begin(ctx)
    test_nested = {"a": [1, 2], "b": struct(c = {"d": 3})}
    expected = _NL.join([
        "{",
        "    \"a\": [",
        "        1,",
        "        2,",
        "    ],",
        "    \"b\": struct(",
        "        c = {",
        "            \"d\": 3,",
        "        },",
        "    ),",
        "}",
    ])
    asserts.equals(env, _normalized_lines(expected), _normalized_lines(pprint(test_nested)))
    return unittest.end(env)

pprint_nested_test = unittest.make(_test_pprint_nested)

