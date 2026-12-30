"Vim's own markdown syntax hides ** and _ (conceallevel=2), but not ` and link
"addresses: the same items again, with conceal. The code patterns must not match
"the ``` of a code block.
syn clear markdownCode markdownLinkText markdownLink
syn region markdownCode matchgroup=markdownCodeDelimiter start="`\@1<!``\@!" end="`" keepend contains=markdownLineStart concealends
syn region markdownCode matchgroup=markdownCodeDelimiter start="`\@1<!```\@! \=" end=" \=``" keepend contains=markdownLineStart concealends
syn region markdownLinkText matchgroup=markdownLinkTextDelimiter start="!\=\[\%(\_[^][]*\%(\[\_[^][]*\]\_[^][]*\)*]\%( \=[[(]\)\)\@=" end="\]\%( \=[[(]\)\@=" nextgroup=markdownLink,markdownId skipwhite contains=@markdownInline,markdownLineStart concealends
syn region markdownLink matchgroup=markdownLinkDelimiter start="(" end=")" keepend contained conceal
