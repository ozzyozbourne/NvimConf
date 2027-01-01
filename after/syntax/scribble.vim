" Keep literal code blocks such as @wgsl|{...}| free of Scribble commands.
syntax region scribbleLiteral matchgroup=Delimiter start=/|{/ end=/}|/ keepend
highlight default link scribbleLiteral String
highlight default link atIdentifier Function
