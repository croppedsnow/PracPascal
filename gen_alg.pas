program genalgorithm; 
const NumPopul = 10; NumBit = 9;  r1a = 2; r1b = 9; r1c = 3; r1d = 2; r1max = 2000; // Начальные условия
                                  r2a = 3; r2b = 2; r2c = 5; r2d = 4; r2max = 3000;
                                  r3a = 4; r3b = 3; r3c = 5; r3d = 10; r3max = 10000;
                                  mina = 3; minb = 0; minc = 0; mind = 5;
                                  maxa = 10; maxb = 2048; maxc = 2048; maxd = 2048;
                                  costa = 2; costb = 3; costc = 4; costd = 8;
type BinNum = array [0..NumBit] of integer;
     IndBin = array [1..4] of BinNum;
     Indd = record x: IndBin; next: ^Indd; end; Ind = ^Indd;
     IndDecd = record prof: integer; next: ^IndDecd; end; IndDec = ^IndDecd;
     ProtSel = array [1..2] of IndBin;
     Rould = record seg: real; indiv: IndBin; next: ^Rould; end; Roul = ^Rould;
     
var N: Ind; prof: IndDec; ProbCross, ProbMut: real; NumMut, NumCross, CountBest, CountWorst, Test, CountIterStop: integer;

//Вывод популяции с целевой функцией
procedure WritePopul(var N: Ind; var prof: IndDec);
var p: Ind; q: IndDec; i, j: integer; dec: array [1..4] of integer;
begin
  p := N; q := prof;
  while p <> nil do
  begin
    for i := 1 to 4 do // Подсчет целевой функции для особи
    begin
      dec[i] := 0;
      for j := 0 to NumBit do
        dec[i] := dec[i] + p^.x[i][j] * round(exp(ln(2) * (NumBit - j))); 
    end;
    
    for i := 1 to 4 do
    begin
      for j := 0 to NumBit do
        write(p^.x[i][j]);
      
      write(' ');
    end;
    writeln(dec[1], ' ', dec[2], ' ', dec[3], ' ', dec[4], ' ', q^.prof);
    p := p^.next;
    q := q^.next;
  end;
end;

//Удаление списка целевой функции от популяции
procedure DelProf(var prof: IndDec);
begin
  if prof^.next <> nil then
    DelProf(prof^.next);
  
  dispose(prof);
end;

//Удаление списка популяции
procedure DelPopul(var N: Ind);
begin
  if N^.next <> nil then
    DelPopul(N^.next);
  
  dispose(N);
end;

//Удаление списка рулетки
procedure DelRoul(var r: Roul);
begin
  if r^.next <> nil then
    DelRoul(r^.next);
  
  dispose(r);
end;

//Проверка условий на особь
function Check(var x: IndBin): boolean;
var i, j: integer; dec: array [1..4] of integer;
begin
  for i := 1 to 4 do // Подсчет целевой функции для особи
  begin
    dec[i] := 0;
    for j := 0 to NumBit do
      dec[i] := dec[i] + x[i][j] * round(exp(ln(2) * (NumBit - j))); 
  end;
  
  if ((r1a * dec[1] + r1b * dec[2] + r1c * dec[3] + r1d * dec[4]) <= r1max) and // Проверка условий
     ((r2a * dec[1] + r2b * dec[2] + r2c * dec[3] + r2d * dec[4]) <= r2max) and
     ((r3a * dec[1] + r3b * dec[2] + r3c * dec[3] + r3d * dec[4]) <= r3max) and
     (dec[1] >= mina) and (dec[2] >= minb) and (dec[3] >= minc) and (dec[4] >= mind) and
     (dec[1] <= maxa) and (dec[2] <= maxb) and (dec[3] <= maxc) and (dec[4] <= maxd) then
    Check := True
  else
    Check := False;
end;

//Целевая функция
procedure ProfPopul(var N: Ind; var prof: IndDec);
var p: Ind; q: IndDec; dec: array [1..4] of integer; i, j: integer; 
begin
  p := N;
  DelProf(prof);
  new(prof);
  q := prof;
  while p <> nil do
  begin
    for i := 1 to 4 do // Вычисление целевой функции особи
    begin
      dec[i] := 0;
      for j := 0 to NumBit do
      begin
        dec[i] := dec[i] + p^.x[i][j] * round(exp(ln(2) * (NumBit - j)));
      end;
    end;
    
    if Check(p^.x) then // Проверка, особь подходит под условия задачи, или нет
      q^.prof := costa * dec[1] + costb * dec[2] + costc * dec[3] + costd * dec[4]
    else
      q^.prof := 0;
    
    if p^.next <> nil then // Проверка на конец списка
    begin
      new(q^.next);
      q := q^.next;
    end;
    p := p^.next;
  end;
  q^.next := nil;
end;

//Создание изначальной популяции
procedure FirstPopul(var N: Ind);
var p: Ind; i, j, k: integer;
begin
  p := N;
  i := 0;
  while i < NumPopul do
  begin
    for j := 1 to 4 do // Создание рандомной особи
      for k := 0 to NumBit do
        p^.x[j][k] := random(2);
     
    if Check(p^.x) then // Проверка, подходит ли особь под условия задачи
    begin
      i := i + 1;
      if i < NumPopul then // Если подходит, то добавляем в популяцию
        new(p^.next)
      else
        p^.next := nil;
      
      p := p^.next;
    end;
  end;
end;

//Двухточечное скрещивание
procedure CrossingPopul(var N: Ind; ProbCross: real; NumCross: integer);
var first, second, p: Ind; cross1, cross2: IndBin; i, j, NumVar, bit, point1, point2, pair1, pair2, sw: integer; 
begin
  for i := 1 to NumCross do
  begin
    if random() > ProbCross then // Проверка, будет ли произведено скрещивание
      continue;
    
    first := N;
    second := N;
    pair1 := random(NumPopul) + 1; // Нахождение пары особей, которую будем скрещивать
    pair2 := random(NumPopul) + 1;
    while pair2 = pair1 do     
      pair2 := random(NumPopul) + 1;
    
    for j := 2 to pair1 do
      first := first^.next;
    
    for j := 2 to pair2 do
      second := second^.next;
    
    cross1 := first^.x;
    cross2 := second^.x;
    
    point1 := random((NumBit + 1) * 4 - 2) + 1; // Отрезок, в котором произойдет обмен генами
    point2 := random((NumBit + 1) * 4 - point1 - 1) + 1 + point1;
    
    for j := point1 to point2 do // Обмен генами
    begin
      NumVar := j div (NumBit + 1) + 1;
      bit := j mod (NumBit + 1);
      sw := cross1[NumVar][bit];
      cross1[NumVar][bit] := cross2[NumVar][bit];
      cross2[NumVar][bit] := sw;
    end;
    
    p := N;
    while p^.next <> nil do
      p := p^.next;
      
    new(p^.next); // Добавление особей в популяцию
    p := p^.next;
    p^.x := cross1;
    new(p^.next);
    p^.next^.x := cross2;
    p^.next^.next := nil;
  end;
end;

//Мутация реверсом строки
procedure Mutation(var N: Ind; ProbMut: real; NumMut: integer);
var p: Ind; len, mut, point1, point2, NumVar1, bit1, NumVar2, bit2, i, j, sw: integer; x: IndBin;
begin
  p := N;
  len := 0;
  while p <> nil do // Нахождение количества особей в популяции
  begin
    p := p^.next;
    len := len + 1;
  end;
  
  for i := 1 to NumMut do
  begin
    if random() > ProbMut then // Проверка, произойдет ли мутация
      continue;
    
    mut := random(len); // Берем рандомную особь, которая будет мутировать
    p := N;
    for j := 1 to mut do
      p := p^.next;
    
    x := p^.x;
    point1 := random((NumBit + 1) * 4 - 2) + 1; // Отрезок, на котором произойдет мутация
    point2 := random((NumBit + 1) * 4 - point1 - 1) + 1 + point1;
    
    while point1 < point2 do // Реверс битовой строки
    begin
      NumVar1 := point1 div (NumBit + 1) + 1;
      NumVar2 := point2 div (NumBit + 1) + 1;
      bit1 := point1 mod (NumBit + 1);
      bit2 := point2 mod (NumBit + 1);
      sw := x[NumVar1][bit1];
      x[NumVar1][bit1] := x[NumVar2][bit2];
      x[NumVar2][bit2] := sw; 
      point1 := point1 + 1;
      point2 := point2 - 1;
    end;
    
    while p^.next <> nil do
      p := p^.next;
    
    new(p^.next); // Добавление мутировавшей особи в популяцию
    p := p^.next;
    p^.x := x;
    p^.next := nil;
  end;
end;

//Вычисление 2 лучших и 2 худших решений популяции
procedure MaxMinInd(var MaxI, MinI: ProtSel; var prof: IndDec; var N: Ind);
var prof1, prof2, sw: integer; p: Ind; q: IndDec;
begin
  p := N;
  q := prof;
  MaxI[1] := p^.x; MaxI[2] := p^.next^.x;
  prof1 := q^.prof;
  prof2 := q^.next^.prof;
  p := p^.next^.next;
  q := q^.next^.next;
  while p <> nil do //Ищем 2 максимальных значения
  begin
    if q^.prof > prof1 then
    begin
      MaxI[2] := MaxI[1];
      prof2 := prof1;
      MaxI[1] := p^.x;
      prof1 := q^.prof;
    end
    else 
    if q^.prof > prof2 then
    begin
      MaxI[2] := p^.x;
      prof2 := q^.prof;
    end;
    
    p := p^.next;
    q := q^.next;
  end;
  p := N; q := prof;
  MinI[1] := MaxI[2]; MinI[2] := MaxI[1];
  sw := prof1;
  prof1 := prof2;
  prof2 := sw;
  while p <> nil do //Ищем 2 минимальных значения
  begin
    if (q^.prof < prof1) and (q^.prof <> 0) then
    begin
      MinI[2] := MinI[1];
      prof2 := prof1;
      prof1 := q^.prof;
      MinI[1] := p^.x;
    end
    else 
    if (q^.prof < prof2) and (q^.prof <> 0) then
    begin
      prof2 := q^.prof;
      MinI[2] := p^.x;
    end;
    
    p := p^.next;
    q := q^.next;
  end;
end;

//Селекция на основе рулетки
procedure Selection(var prof: IndDec; CountBest, CountWorst: integer; var N: Ind);
var BestI, WorstI: ProtSel; SecRoul, s: Roul; NewN, p: Ind; q: IndDec;
    i, save, SumProf: longint; rand: real;
begin
  MaxMinInd(BestI, WorstI, prof, N);
  SumProf := 0;
  new(SecRoul);
  s := SecRoul;
  p := N;
  q := prof;
  save := 0;
  while p <> nil do
  begin
    s^.seg := q^.prof + save;
    s^.indiv := p^.x;
    save := round(s^.seg);
    SumProf := SumProf + q^.prof;
    if p^.next = nil then
      break;
    
    new(s^.next);
    s := s^.next;
    q := q^.next;
    p := p^.next;
  end;
  
  s^.next := nil;
  s := SecRoul;
  while s <> nil do
  begin
    s^.seg := s^.seg / SumProf;
    s := s^.next;
  end;
  
  new(NewN);
  p := NewN;
  for i := 1 to CountBest do
  begin
    p^.x := BestI[i];
    new(p^.next);
    p := p^.next;
  end;
  
  for i := 1 to CountWorst do
  begin
    p^.x := WorstI[i];
    new(p^.next);
    p := p^.next;
  end;
  
  for i := (CountWorst + CountBest + 1) to NumPopul do
  begin
    rand := random();
    s := SecRoul;
    while s^.seg  < rand do
      s := s^.next;
    
    p^.x := s^.indiv;
    if i = NumPopul then
      break;
    
    new(p^.next);
    p := p^.next;
  end;
  
  p^.next := nil;
  DelPopul(N);
  DelRoul(SecRoul);
  N := NewN;
end;

//Вычисление наилучшего решения генетическим алгоритмом
procedure MaxValue(var N: Ind; var prof: IndDec; ProbCross, ProbMut: real; NumMut, NumCross, CountBest, CountWorst, test, CountIterStop: integer);
var istop, iall, MaxVal, i, j, dec: integer; p: Ind; q: IndDec; MaxInd: IndBin;
begin
  istop := 0;
  iall := 1;
  MaxVal := 0;
  FirstPopul(N);
  if test = 1 then 
  begin
    writeln('Iteration: ', iall);
    writeln('Population and Profit: ');
    ProfPopul(N, prof);
    WritePopul(N, prof);
  end;
  while istop < CountIterStop do
  begin
    CrossingPopul(N, ProbCross, NumCross);
    if test = 1 then 
    begin
      writeln('Iteration: ', iall);
      writeln('Operation: Crossing');
      writeln('Population and Profit: ');
      ProfPopul(N, prof);
      WritePopul(N, prof);
    end;
    Mutation(N, ProbMut, NumMut);
    if test = 1 then 
    begin
      writeln('Operation: Mutation');
      writeln('Population and Profit: ');
      ProfPopul(N, prof);
      WritePopul(N, prof);
    end;
    ProfPopul(N, prof);
    Selection(prof, CountBest, CountWorst, N);
    if test = 1 then 
    begin
      writeln('Operation: Selection');
      writeln('Population and Profit: ');
      ProfPopul(N, prof);
      WritePopul(N, prof);
    end;
    ProfPopul(N, prof);
    p := N; 
    q := prof;
    while p <> nil do
    begin
      if MaxVal < q^.prof then
      begin
        MaxVal := q^.prof;
        MaxInd := p^.x;
        istop := 0;
      end;
      
      p := p^.next;
      q := q^.next;
    end;
    
    istop := istop + 1;
    iall := iall + 1;
  end;
  
  writeln('Best value: ', MaxVal);
  write('Population: ');
  for i := 1 to 4 do
  begin
    dec := 0;
    for j := 0 to NumBit do
      dec := dec + MaxInd[i][j] * round(exp(ln(2) * (NumBit - j)));
    
    write(dec, ' ');
  end;
  writeln;
  writeln('Iteration: ', iall);
end;

//Вычисление наилучшего решения перебором
procedure Perebor;
var x1, x2, x3, x4, a, b, c, d, MaxVal: integer;
begin
  MaxVal := 0;
  x1 := 0; x2 := 0; x3 := 0; x4 := 0;
  for a := mina to 666 do
    for b := minb to 400 do
      for c := minc to 200 do
        for d := mind to 100 do
        begin
          if (MaxVal < (costa * a + costb * b + costc * c + costd * d)) and
             ((r1a * a + r1b * b + r1c * c + r1d * d) <= r1max) and
             ((r2a * a + r2b * b + r2c * c + r2d * d) <= r2max) and
             ((r3a * a + r3b * b + r3c * c + r3d * d) <= r3max) then
          begin
            MaxVal := costa * a + costb * b + costc * c + costd * d;
            x1 := a; x2 := b; x3 := c; x4 := d;
          end;
        end;
  
  writeln(MaxVal);
  writeln(x1, ' ', x2, ' ', x3, ' ', x4);
end;

//Входные данные
procedure Input(var ProbCross, ProbMut: real; var NumMut, NumCross, CountBest, CountWorst, Test, CountIterStop: integer);
begin
  write('Mode selection (basic - 0/test - 1): '); read(test); 
  write('Selection: the number of protected best solutions (1-2): '); read(CountBest); 
  write('Selection: the number of protected worst solutions (1-2): '); read(CountWorst); 
  write('Crossing: number of crosses: '); read(NumCross);
  write('Crossing: probability of crosses: '); read(ProbCross); 
  write('Mutation: number of mutations: '); read(NumMut); 
  write('Mutation: probability of mutations: '); read(ProbMut); 
  write('Count of iteration without changes to stop: '); read(CountIterStop);
end;

//Данные полученные перебором 2176   572 64 5 10
begin
  randomize;
  new(prof);
  new(N);
  prof^.next := nil;
  //Input(ProbCross, ProbMut, NumMut, NumCross, CountBest, CountWorst, Test, CountIterStop);
  //MaxValue(N, prof, ProbCross, ProbMut, NumMut, NumCross, CountBest, CountWorst, Test, CountIterStop);
  MaxValue(N, prof, 0.9, 0.6, 5, 5, 1, 1, 1, 30);
  //Perebor;
  DelProf(prof);
  DelPopul(N);
end.
