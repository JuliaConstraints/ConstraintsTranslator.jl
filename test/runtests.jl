using Test, ConstraintsTranslator
import XCSP3

@testset "XCSP3 translation" begin
    calls = Ref(0)
    function formalize(request)
        calls[] += 1
        @test request.description == "Choose two different digits."
        @test request.target == "XCSP3"
        @test request.context["limit"] == 9
        return """
        <instance format="XCSP3" type="CSP">
          <variables><var id="a">0..9</var><var id="b">0..9</var></variables>
          <constraints><allDifferent>a b</allDifferent></constraints>
        </instance>"""
    end
    instance = translate("Choose two different digits."; formalizer = formalize,
        context = Dict("limit" => 9))
    @test calls[] == 1
    @test instance isa XCSP3.Instance
    @test length(instance.variables) == 2
    @test length(instance.constraints) == 1
    @test translate("Reuse the model"; formalizer = Returns(instance)) === instance
    @test XCSP3.parse_instance(XCSP3.write_instance(instance)).type == "CSP"

    xml = """<instance format="XCSP3" type="COP">
        <variables><var id="cost">1..5</var></variables>
        <constraints><intension>ge(cost,2)</intension></constraints>
        <objectives><minimize>cost</minimize></objectives></instance>"""
    cop = translate("Minimize cost"; formalizer = Returns(xml))
    @test cop.type == "COP"
    @test length(cop.objectives) == 1
    @test occursin("minimize", XCSP3.write_instance(cop))
    @test_throws ArgumentError prepare_translation("   ")
    @test_throws ArgumentError translate("invalid"; formalizer = Returns(42))
    @test_throws ArgumentError translate("invalid"; formalizer = Returns("<other/>"))
    @test_throws ArgumentError translate("invalid"; formalizer = Returns(XCSP3.Instance(type="unknown")))
    @test_throws ArgumentError translate("invalid"; formalizer = Returns(XCSP3.Instance(format="other", type="CSP")))
end

@testset "Structured XCSP3 input" begin
    leaf(tag, text; attrs = Dict{String,String}()) =
        XCSP3.CoreElement(tag, attrs, text, XCSP3.CoreElement[])
    section(tag, item) = XCSP3.CoreElement(tag, Dict{String,String}(), "", [item])
    function formalize(request)
        limit = request.context["limit"]
        variable = leaf("var", "0..$limit"; attrs = Dict("id" => "x"))
        rule = leaf("intension", "gt(x,0)")
        return XCSP3.CoreElement("instance", Dict("format" => "XCSP3", "type" => "CSP"),
            "", [section("variables", variable), section("constraints", rule)])
    end
    model = translate("Positive integer"; context = Dict("limit" => 17), formalizer = formalize)
    @test model isa XCSP3.Instance
    @test occursin("0..17", XCSP3.write_instance(model))
    @test occursin("gt(x,0)", XCSP3.write_instance(model))
end

import Aqua
Aqua.test_all(ConstraintsTranslator)
