# API and migration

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

## Error handling

An empty description raises an `ArgumentError`. A formalizer can reject
unsupported descriptions or missing data by throwing an exception. The
caller receives that exception directly. Parsing can detect malformed XML.
A successfully parsed instance still requires domain-specific checks against
the original request.

## Public functions

```@autodocs
Modules = [ConstraintsTranslator]
Private = false
```
