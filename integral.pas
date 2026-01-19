program integ; 
type cf = function (x: real): real;
var s1, s2, s3, root12, root23, root13, s: real; t: integer;
  

function f1(x: real): real; begin f1 := ln(x) end;
function f2(x: real): real; begin f2 := -2*x+14 end;
function f3(x: real): real; begin f3 := 1/(2-x) + 6 end;
//Производные функций
function f_1(x: real): real; begin f_1 := 1/x end;
function f_2(x: real): real; begin f_2 := -2 end;
function f_3(x: real): real; begin f_3 := 1/sqr(2-x) end;

//Примеры для проверки функций
function f0(x: real): real; begin f0 := 0 end;
function f4(x: real): real; begin f4 := ln(x)/ln(2) end;
function f5(x: real): real; begin f5 := x+1 end;
function f6(x: real): real; begin f6 := 1/x - 1 end;
function f7(x: real): real; begin f7 := 1/x + 1 end;
function f8(x: real): real; begin f8 := exp(x) - 1 end;
function f9(x: real): real; begin f9 := 1/x end;
function f10(x: real): real; begin f10 := exp(x) end;
//Производные функций
function f_4(x: real): real; begin f_4 := 1/(x * ln(2)) end;
function f_5(x: real): real; begin f_5 := 1 end;
function f_6(x: real): real; begin f_6 := -1/sqr(x) end;
function f_7(x: real): real; begin f_7 := -1/sqr(x) end;
function f_8(x: real): real; begin f_8 := exp(x) end;


function sub(f, g: cf; x: real): real; begin sub := f(x) - g(x) end; //Разность функций

function root(f, g, f1, g1: cf; a, b, eps1: real; t: integer): real; //Подсчет точки пересечения функций f и g методом касательных с точностью eps1
var x: real; i: integer;
begin
  //Проверка на то, с какой стороны использовать метод касательных
  if ((sub(f, g, (a + b) / 2) > (sub(f, g, a) + sub(f, g, b))/2) and (sub(f1, g1, (a + b) / 2) > 0)) or ((sub(f, g, (a + b) / 2) < (sub(f, g, a) + sub(f, g, b))/2) and (sub(f1, g1, (a + b) / 2) < 0)) then
  begin  
    x := a;
    if t = 1 then writeln('Применяем метод касательных слева ');
  end
  else
  begin
    x := b;
    if t = 1 then writeln('Применяем метод касательных справа ');
  end;
  
  i := 0;
  while (sub(f, g, x) * sub(f, g, x + eps1) > 0) and (sub(f, g, x) * sub(f, g, x-eps1) > 0) do //Приближаемся к точке до точности eps1
  begin
    i := i + 1;
    x := x - sub(f, g, x)/sub(f1, g1, x);
    if t = 1 then writeln('i: ', i,' x: ', x:4:10);
  end;
  root := x;
end;

function integral(f: cf; a, b, eps2: real; t: integer): real; //Подсчет площади под графиком методом прямоугольников функций f с точностью eps2
var integ1, integ2, h: real; i, n: longint;
begin
  h := (b - a)/2;
  integ1 := (b - a) * f((a + b)/2);
  integ2 := h * (f(a + h/2) + f(a + 1.5 * h));
  n := 2;
  if t = 1 then writeln('n:', n, ' res: ', integ2:4:10);
  while abs((integ1 - integ2))/3 > eps2 do
  begin
    n := n * 2;
    integ1 := integ2;
    integ2 := 0;
    h := (b - a)/n;
    
    for i := 0 to n - 1 do
      integ2 := integ2 + f(a + (i + 0.5) * h);// Cумма высот всех прямоугольников
    
    integ2 := integ2 * h;//Суммарная площадь прямоугольников
    if t = 1 then writeln('n:', n, ' res: ', integ2:4:10);
  end;
  integral := integ2;
end;

begin
  write('0 - подсчет из задания, 1 - тесты, 2 - проверка на выбор eps, 3 - тестовый режим: ');
  readln(t);
  if t = 0 then
  begin
    //Просто подсчет необходимой площади
    root12 := root(@f1, @f2, @f_1, @f_2,  5, 7, 0.0001, t);
    root23 := root(@f2, @f3, @f_2, @f_3, 3, 5, 0.0001, t);
    root13 := root(@f1, @f3, @f_1, @f_3, 2.01, 3, 0.0001, t);
    s1 := integral(@f1, root13, root12, 0.001, t);
    s2 := integral(@f2, root23, root12, 0.001, t);
    s3 := integral(@f3, root13, root23, 0.001, t);
    s := s2 + s3 - s1;
    writeln(s:4:3);
  end
  else
  if t = 1 then
  begin
    //Тесты для функций 
    writeln('Тесты для root:');
    writeln('log2(x), реальное пересечение с Ох при x = 1');
    writeln(root(@f4, @f0, @f_4, @f0, 0.5, 2, 0.00001, t):4:10);
    writeln;
    writeln('x + 1, реальное пересечение с Ох при x = -1');
    writeln(root(@f5, @f0, @f_5, @f0, -2, 0, 0.00001, t):4:10);
    writeln;
    writeln('1/x - 1, реальное пересечение с Ох при x = 1');
    writeln(root(@f6, @f0, @f_6, @f0, 0.5, 2, 0.00001, t):4:10);
    writeln;
    writeln('1/x + 1, реальное пересечение с Ох при x = -1');
    writeln(root(@f7, @f0, @f_7, @f0, -2, -0.5, 0.00001, t):4:10);
    writeln;
    writeln('e^x - 1, реальное пересечение с Ох при x = 0');
    writeln(root(@f8, @f0, @f_8, @f0, -1, 1, 0.00001, t):4:10);
    writeln;
    
    writeln('Тесты для integral');
    
    writeln('x + 1, площадь на отрезке [-1, 1]');
    writeln('Реальная площадь функции: ', 2);
    writeln('Площадь посчитанная методом: ');
    writeln(integral(@f5, -1, 1, 0.01, t):4:10);
    writeln;
    writeln('1/x, площадь на отрезке [1, 3]');
    writeln('Реальная площадь функции: ', (ln(3) - ln(1)):4:10);
    writeln('Площадь посчитанная методом: ');
    writeln(integral(@f9, 1, 3, 0.0001, t):4:10);
    writeln;
    writeln('e^x, площадь на отрезке [19, 20]');
    writeln('Реальная площадь функции: ', (exp(20) - exp(19)):4:10);
    writeln('Площадь посчитанная методом: ');
    writeln(integral(@f10, 19, 20, 0.1, t):4:10);
  end
  else
  if t = 2 then
  begin
    //Доказательство достаточности eps1 и eps2
    writeln('eps1 = 0.00001');
    writeln('lnx');
    writeln(integral(@f1, 2.00001, 6.99999, 0.0001, t):4:10);
    writeln(integral(@f1, 2, 7, 0.001, t):4:10);
    writeln;
    writeln('-2x + 14');
    writeln(integral(@f2, 2.00001, 4.99999, 0.0001, t):4:10);
    writeln(integral(@f2, 2, 5, 0.001, t):4:10);
    writeln;
    writeln('1/(2-x) + 6');
    writeln(integral(@f3, 3.00001, 6.99999, 0.0001, t):4:10);
    writeln(integral(@f3, 3, 7, 0.001, t):4:10);
    writeln;
    s := abs(integral(@f1, 2.00001, 6.99999, 0.0001, t) - integral(@f1, 2, 7, 0.0001, t) + integral(@f2, 2.00001, 4.99999, 0.0001, t) - integral(@f2, 2, 5, 0.0001, t) + integral(@f3, 3.00001, 6.99999, 0.0001, t) - integral(@f3, 3, 7, 0.0001, t));
    writeln('eps = ', s:4:10);
    writeln('max_eps = ', (s + 0.0003 + 0.0003):4:10);
    writeln;
    writeln('eps1 = 0.0001');
    writeln('lnx');
    writeln(integral(@f1, 2.0001, 6.9999, 0.0001, t):4:10);
    writeln(integral(@f1, 2, 7, 0.001, t):4:10);
    writeln;
    writeln('-2x + 14');
    writeln(integral(@f2, 2.0001, 4.9999, 0.0001, t):4:10);
    writeln(integral(@f2, 2, 5, 0.001, t):4:10);
    writeln;
    writeln('1/(2-x) + 6');
    writeln(integral(@f3, 3.0001, 6.9999, 0.0001, t):4:10);
    writeln(integral(@f3, 3, 7, 0.001, t):4:10);
    writeln;
    s := abs(integral(@f1, 2.0001, 6.9999, 0.0001, t) - integral(@f1, 2, 7, 0.0001, t) + integral(@f2, 2.0001, 4.9999, 0.0001, t) - integral(@f2, 2, 5, 0.0001, t) + integral(@f3, 3.0001, 6.9999, 0.0001, t) - integral(@f3, 3, 7, 0.0001, t));
    writeln('eps = ', s:4:10);
    writeln('max_eps = ', (s + 0.0003 + 0.0003):4:10);
  end
  else
  begin
    writeln('Пересечение функций lnx и -2x+14:'); //Тестовый режим
    root12 := root(@f1, @f2, @f_1, @f_2,  5, 7, 0.00001, 1);
    writeln('Пересечение функций 1/(2-x)+6 и -2x+14:');
    root23 := root(@f2, @f3, @f_2, @f_3, 3, 5, 0.00001, 1);
    writeln('Пересечение функций lnx и 1/(2-x)+6:');
    root13 := root(@f1, @f3, @f_1, @f_3, 2.01, 3, 0.00001, 1);
    writeln('Площадь под lnx');
    s1 := integral(@f1, root13, root12, 0.0001, 1);
    writeln('Площадь под -2х+14');
    s2 := integral(@f2, root23, root12, 0.0001, 1);
    writeln('Площадь под 1/(2-х)+6');
    s3 := integral(@f3, root13, root23, 0.0001, 1);
    s := s2 + s3 - s1;
    writeln('Итоговая площадь: ', s:4:10);
  end;
end.
