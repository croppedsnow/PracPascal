program polinom;
type mon = record koif, deg: integer; next: ^mon; end; chain = ^mon;
var inp: char; h: chain;

procedure sort_pol(var h, el: chain); //Вставляет очередной одночлен в многочлен на правильное место
var p:chain;
begin
  p := h;
  if p^.deg > el^.deg then begin
    while (p^.next <> nil) and (p^.next^.deg > el^.deg) do
      p := p^.next;
  
    if p^.next = nil then begin
      if p^.deg < el^.deg then begin
        el^.next := p;
        h := el;
      end
      else
        p^.next := el;
        
    end
    else begin
      el^.next := p^.next;
      p^.next := el;
    end;
  end
  else begin
    h := el;
    el^.next := p;
  end;   
end;

procedure input_pol(var h: chain); //Преобразование из символов в однонаправленный список
var num, minus: integer; p: chain; nach: boolean;
begin
  num := 0; minus := 1;
  nach := true;
  new(p);
  p^.koif := 0; p^.deg := 0; p^.next := nil;
  read(inp);
  while inp <> ' ' do begin
    if (inp <= '9') and (inp >= '0') then begin
      num := num * 10 + (ord(inp) - ord('0'));
    end
    else begin
      if inp = 'x' then begin
        if num = 0 then p^.koif := minus
        else p^.koif := num * minus;
        
        num := 0;
      end
      else begin
        if ((inp = '+') or (inp = '-')) and (not nach) then begin
          if p^.koif = 0 then begin
            p^.koif := num * minus;
            p^.deg := 0;
          end
          else 
            if num = 0 then p^.deg := 1
            else p^.deg := num;
          
          num := 0;
          if h = nil then
            h := p
          else
            sort_pol(h, p);
          
          new(p);
          p^.deg := 0; p^.koif := 0; p^.next := nil;
          if inp = '+' then minus := 1
          else minus := -1;
        end
        else
          if inp = '+' then minus := 1
          else minus := -1;
      end;
    end;
    nach := false;
    read(inp);
  end;
  
  if p^.koif = 0 then begin
    p^.koif := num * minus;
    p^.deg := 0;
  end
  else 
    if num = 0 then p^.deg := 1
    else p^.deg := num;
  
  if h = nil then
    h := p
  else
    sort_pol(h, p);
          
end;

procedure derivat(var h: chain); //Подсчет производной многочлена
var p:chain;
begin
  p := h;
  if p^.next <> nil then begin
    
    while p^.next^.next <> nil do begin
      p^.koif := p^.koif * p^.deg;
      p^.deg := p^.deg - 1;
      p := p^.next;
    end;
    
    p^.koif := p^.koif * p^.deg;
    p^.deg := p^.deg - 1;
    if p^.next^.deg = 0 then begin
      dispose(p^.next);
      p^.next := nil;
    end
    else begin
      p := p^.next;
      p^.koif := p^.koif * p^.deg;
      p^.deg := p^.deg - 1;
    end;
    
  end
  else begin
    if p^.deg = 0 then 
      p^.koif := 0
    else begin
      p^.koif := p^.koif * p^.deg;
      p^.deg := p^.deg - 1;
    end;
      
  end;
end;

procedure write_pol(var h: chain); //Вывод многочлена
var p: chain;
begin
  p := h;
  while p^.next <> nil do begin
    if (p^.koif <> 1) and (p^.koif <> -1) then
      write(p^.koif)
    else
      if p^.deg = 0 then
        write(p^.koif)
      else
        if p^.koif = -1 then
          write('-');
    
    if p^.deg <> 0 then
      write('x');
    
    if p^.deg > 1 then
      write('^', p^.deg);
    
    p := p^.next;
    if p^.koif > 0 then
      write('+');
  end;
  
  if (p^.koif <> 1) and (p^.koif <> -1) then
    write(p^.koif)
  else
    if p^.deg = 0 then
      write(p^.koif)
    else
      if p^.koif = -1 then
        write('-');
  
  if p^.deg <> 0 then
    write('x');
  
  if p^.deg > 1 then
    write('^', p^.deg);
  
end;

procedure delete_chain(var h: chain); // Удаление списка
begin
  if h <> nil then
    delete_chain(h^.next);
  dispose(h);
end;

begin
  h := nil;
  input_pol(h);
  writeln;
  write_pol(h);
  writeln;
  derivat(h);
  write_pol(h);
  delete_chain(h);
  writeln;
end.