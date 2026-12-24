-- An item's description in lines of up to 58 letters.
return function(text)
    local lines, line = {}, ''
    for word in text:gmatch('%S+') do
        if #line + #word + 1 > 58 then lines[#lines + 1], line = line, word
        else line = line == '' and word or line .. ' ' .. word end
    end
    lines[#lines + 1] = line
    return lines
end
