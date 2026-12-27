module Translations
using ConstraintsTranslator, XCSP3

const description = "Choose two distinct integers between 1 and n."
const xml = """<instance format="XCSP3" type="CSP">
<variables><var id="a">1..3</var><var id="b">1..3</var></variables>
<constraints><allDifferent>a b</allDifferent></constraints></instance>"""

prepare() = (; data = Dict("n" => 3), model = parse_instance(xml))
request(ctx) = prepare_translation(description; context = ctx.data)
parsed(ctx) = translate(ctx.model)
translate_xml(ctx) = translate(description; formalizer = _ -> xml, context = ctx.data)

check_request(ctx, result) = result.context === ctx.data &&
    result.description == description && result.target == "XCSP3"
check_model(ctx, result) = result.constraints == ctx.model.constraints &&
    verify_integer_assignment(result, Dict("a" => 1, "b" => 2)) &&
    !verify_integer_assignment(result, Dict("a" => 1, "b" => 1))

function make_case(params)
    operation, verify = Dict("request" => (request, check_request),
        "parsed" => (parsed, check_model), "xml" => (translate_xml, check_model))[params["mode"]]
    return (; prepare, operation, verify)
end
end
