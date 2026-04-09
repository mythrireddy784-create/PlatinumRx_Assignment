def convert_minutes(minutes):
    hrs = minutes // 60
    mins = minutes % 60
    
    if hrs == 1:
        return f"{hrs} hr {mins} minutes"
    else:
        return f"{hrs} hrs {mins} minutes"

# Example
print(convert_minutes(130))
print(convert_minutes(110))



def remove_duplicates(s):
    result = ""
    
    for ch in s:
        if ch not in result:
            result += ch
            
    return result

# Example
print(remove_duplicates("programming"))
