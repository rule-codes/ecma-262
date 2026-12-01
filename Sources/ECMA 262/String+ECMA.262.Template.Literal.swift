extension String {
    public init(_ literal: ECMA.`262`.Template.Literal) {
        self = "`" + literal.characters + "`"
    }
}
