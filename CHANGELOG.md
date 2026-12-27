# Changelog

## 1.0.0

Translate models to XCSP3 independently of the solver and learning stack.

## 0.2.1

Target XCSP3 0.0.5 for translation and documentation examples.

## 0.2.0

**Breaking change.** `translate` returns an `XCSP3.Instance`. Remove the
`backend` keyword and supply a formalizer that returns XCSP3 XML, an
instance element or an instance. See the [migration example](README.md).
Applications handle solving separately.
