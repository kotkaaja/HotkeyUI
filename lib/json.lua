--[=================================================================================[
  Copyright (C) 2010-2012 by Jeffrey Friedl <jfriedl@gmail.com>

  This library is free software ... see license at end of file.
--]=================================================================================]
local _VERSION = "2.2.1"
--
-- Expose one function to the outside world
--
local json = { }

--
-- Local function to take a string and return a table
--
local function decode(s, pos)
   pos = pos or 1
   local function next_char(p)
      return string.sub(s, p, p)
   end
   local function next_chars(p, n)
      return string.sub(s, p, p + n - 1)
   end
   local function skip_whitespace(p)
      while true do
         local c = next_char(p)
         if c == ' ' or c == '\t' or c == '\n' or c == '\r' then
            p = p + 1
         else
            return p
         end
      end
   end
   local function decode_string(p)
      local start_pos = p
      p = p + 1 -- skip leading quote
      local text = ""
      while true do
         local c = next_char(p)
         if c == '\\' then
            local e = next_char(p + 1)
            if e == '"' or e == '\\' or e == '/' then
               text = text .. e
               p = p + 2
            elseif e == 'b' then
               text = text .. "\b"
               p = p + 2
            elseif e == 'f' then
               text = text .. "\f"
               p = p + 2
            elseif e == 'n' then
               text = text .. "\n"
               p = p + 2
            elseif e == 'r' then
               text = text .. "\r"
               p = p + 2
            elseif e == 't' then
               text = text .. "\t"
               p = p + 2
            elseif e == 'u' then
               local hex = next_chars(p + 2, 4)
               -- here we assume that the hex is valid
               text = text .. "\\" .. e .. hex
               p = p + 6
            else
               -- unsupported escape
               return nil, 'unsupported escape sequence', start_pos
            end
         elseif c == '"' then
            p = p + 1
            return p, text
         elseif c == '' then
            return nil, 'unterminated string', start_pos
         else
            text = text .. c
            p = p + 1
         end
      end
   end
   local function decode_number(p)
      local start_pos = p
      local num_str
      num_str, p = string.match(s, "^%-?%d+%.?%d*[eE]?[%+%-]?%d*", p)
      if not num_str then
         return nil, 'invalid number', start_pos
      end
      local num = tonumber(num_str)
      if not num then
         return nil, 'invalid number', start_pos
      end
      return p, num
   end
   local function decode_table(p)
      local start_pos = p
      p = p + 1 -- skip leading bracket
      local t = { }
      while true do
         p = skip_whitespace(p)
         local c = next_char(p)
         if c == ']' then
            p = p + 1
            return p, t
         elseif c == '' then
            return nil, 'unterminated array', start_pos
         end
         if #t > 0 then
            if c ~= ',' then
               return nil, 'expected comma or closing bracket', p
            end
            p = p + 1
         end
         local new_p, val = decode(s, p)
         if not new_p then
            return nil, val, p -- pass on error
         end
         p = new_p
         table.insert(t, val)
      end
   end
   local function decode_object(p)
      local start_pos = p
      p = p + 1 -- skip leading brace
      local obj = { }
      while true do
         p = skip_whitespace(p)
         local c = next_char(p)
         if c == '}' then
            p = p + 1
            return p, obj
         elseif c == '' then
            return nil, 'unterminated object', start_pos
         end
         if next(obj) ~= nil then
            if c ~= ',' then
               return nil, 'expected comma or closing brace', p
            end
            p = p + 1
            p = skip_whitespace(p)
         end
         c = next_char(p)
         if c ~= '"' then
            return nil, 'expected string for object key', p
         end
         local new_p, key = decode_string(p)
         if not new_p then
            return nil, key, p -- pass on error
         end
         p = new_p
         p = skip_whitespace(p)
         if next_char(p) ~= ':' then
            return nil, 'expected colon', p
         end
         p = p + 1
         local new_p, val = decode(s, p)
         if not new_p then
            return nil, val, p -- pass on error
         end
         p = new_p
         obj[key] = val
      end
   end
   pos = skip_whitespace(pos)
   local c = next_char(pos)
   if c == '{' then
      return decode_object(pos)
   elseif c == '[' then
      return decode_table(pos)
   elseif c == '"' then
      return decode_string(pos)
   elseif c == '-' or (c >= '0' and c <= '9') then
      return decode_number(pos)
   elseif c == 't' then
      if next_chars(pos, 4) == 'true' then
         return pos + 4, true
      else
         return nil, 'invalid literal', pos
      end
   elseif c == 'f' then
      if next_chars(pos, 5) == 'false' then
         return pos + 5, false
      else
         return nil, 'invalid literal', pos
      end
   elseif c == 'n' then
      if next_chars(pos, 4) == 'null' then
         return pos + 4, nil -- in Lua, this is nil
      else
         return nil, 'invalid literal', pos
      end
   else
      return nil, 'unexpected character', pos
   end
end
json.decode = function(s)
   if type(s) ~= 'string' then
      return nil, 'expected a string to decode'
   end
   local p, val = decode(s)
   if not p then
      -- 'val' is the error message
      return nil, val
   end
   p = p -1 -- we return the count of characters consumed
   --
   -- allow trailing whitespace
   --
   while p < #s do
       local c = string.sub(s, p+1, p+1)
       if not (c == ' ' or c == '\t' or c == '\n' or c == '\r') then
           return nil, "trailing garbage"
       end
       p = p + 1
   end

   return val
end

json.encode = function(val, as_key)
    if val == nil then
        return "null"

    elseif type(val) == 'string' then
        val = string.gsub(val, '\\', '\\\\')
        val = string.gsub(val, '"', '\\"')
        val = string.gsub(val, '\b', '\\b')
        val = string.gsub(val, '\f', '\\f')
        val = string.gsub(val, '\n', '\\n')
        val = string.gsub(val, '\r', '\\r')
        val = string.gsub(val, '\t', '\\t')
        return '"' .. val .. '"'

    elseif type(val) == 'number' then
        --
        -- Check for infinity and NaN, which are not valid JSON
        --
        if val ~= val or val == math.huge or val == -math.huge then
            return "null"
        end
        return string.format("%.14g", val)

    elseif type(val) == 'boolean' then
        return tostring(val)

    elseif type(val) == 'table' then
        local is_array = true
        if as_key then
            --
            -- When encoding a table that's a key for another table, we
            -- must treat it as an object and not an array.
            --
            is_array = false
        else
            --
            -- First, check if it's an array or an object.
            -- We'll treat it as an array if it has only sequential
            -- integer keys starting at 1.
            --
            local i = 0
            for k in pairs(val) do
                i = i + 1
                if type(k) ~= 'number' or k < 1 or k > i then
                    is_array = false
                    break
                end
            end
        end

        if is_array then
            local parts = { }
            for i = 1, #val do
                table.insert(parts, json.encode(val[i]))
            end
            return '[' .. table.concat(parts, ',') .. ']'
        else
            --
            -- It's an object
            --
            local parts = { }
            for k,v in pairs(val) do
                table.insert(parts, json.encode(tostring(k), true) .. ':' .. json.encode(v))
            end
            return '{' .. table.concat(parts, ',') .. '}'
        end
    else
        error("don't know how to encode " .. type(val))
    end
end

json.version = function() return _VERSION end

return json

--[[=================================================================================
LICENSE

This library is free software; you can redistribute it and/or
modify it under the terms of the MIT license. A copy of the license is
included below.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.

--]=================================================================================]]