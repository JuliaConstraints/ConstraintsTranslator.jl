# ConstraintsTranslator.jl

Translate a description and its data into one `XCSP3.Instance`. The caller
provides a function that formalizes the description. XCSP3.jl is the only
direct dependency.

## Example

This small formalizer recognizes one family of problems. It reads the bound
from the supplied data and rejects any other description.

```julia
using ConstraintsTranslator
import XCSP3

function different_numbers(request)
    request.description == "Choose two distinct integers between 1 and n." ||
        throw(ArgumentError("Unrecognized description"))
    n = request.context["n"]
    n isa Int && n >= 1 || throw(ArgumentError("Expected a positive bound"))
    return """
    <instance format="XCSP3" type="CSP">
      <variables>
        <var id="x">1..$n</var>
        <var id="y">1..$n</var>
      </variables>
      <constraints><allDifferent>x y</allDifferent></constraints>
    </instance>
    """
end

instance = translate("Choose two distinct integers between 1 and n.";
    context = Dict("n" => 9), formalizer = different_numbers)
xml = XCSP3.write_instance(instance)
```

## Interface

`prepare_translation(description; context)` returns a named tuple with the
description, context, target and instructions. `translate` passes that request
to the formalizer exactly once. The result can be XCSP3 XML, a structured
`XCSP3.CoreElement` rooted at an instance, or an `XCSP3.Instance`.

The formalizer is responsible for interpreting the problem and reporting
missing information. Parsing an instance cannot establish whether the model
faithfully represents the original description.

## Migration from 0.1

The result of `translate` is now an XCSP3 instance. Remove the `backend`
keyword and update the formalizer to produce XCSP3. Applications own any
further processing of the instance.
