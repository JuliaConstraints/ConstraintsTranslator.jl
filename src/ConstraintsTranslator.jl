module ConstraintsTranslator

import XCSP3

export prepare_translation, translate

"""
    prepare_translation(description; context=Dict())

Prepare the description and its data for a caller-supplied formalizer.
The target is always a single XCSP3 instance.
"""
function prepare_translation(description::AbstractString; context::AbstractDict = Dict())
    isempty(strip(description)) && throw(ArgumentError("A problem description is required"))
    return (
        description = String(description),
        context = context,
        target = "XCSP3",
        instructions = """Express the problem as one XCSP3 XML instance. Preserve the
        domains, hard constraints and any objective including its direction.
        Report missing information instead of inventing data. Return only the instance.""",
    )
end

"""
    translate(description; formalizer, context=Dict()) -> XCSP3.Instance

Call `formalizer` once with the prepared request. It must return XCSP3 XML,
an XCSP3 instance or an instance element. Parsing checks the representation,
not whether the formalization captures every requirement of the description.
"""
function translate(description::AbstractString; formalizer, context::AbstractDict = Dict())
    request = prepare_translation(description; context)
    result = formalizer(request)
    result isa AbstractString && return translate(XCSP3.parse_instance(result))
    result isa Union{XCSP3.Instance,XCSP3.CoreElement} ||
        throw(ArgumentError("Expected XCSP3 XML, an instance or an instance element"))
    return translate(result)
end

function translate(source::XCSP3.CoreElement)
    return translate(XCSP3.parse_instance(XCSP3.write_instance(source)))
end

function translate(instance::XCSP3.Instance)
    instance.format == "XCSP3" || throw(ArgumentError("Expected XCSP3 format"))
    instance.type in XCSP3.XCSP3_FRAMEWORK_TYPES ||
        throw(ArgumentError("Missing or unsupported XCSP3 framework"))
    return instance
end

end
