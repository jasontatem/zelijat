{$m $2500,0,0 }

program zelijat;

uses crt, dos;

Const
  Installed: Boolean = False;
  Activated: Boolean = False;
  XPDisplayActivated: Boolean = False;
  InvincibilityActivated: Boolean = False;
  ShieldInvincibilityActivated: Boolean = False;
  InfiniteMagicActivated: Boolean = False;

Var
  PInt09: Pointer;

{$f+}

procedure kb_int(Flags, CS, IP, AX, BX, CX, DX, SI, DI, DS, ES, BP:Word); interrupt;

var
  i: byte;
  Port60Val: byte;
  currentXp1: byte;
  CurrentXp2: byte;


begin
  asm
    PUSHF
    CALL PINT09
  end;

  Port60Val := port[$60];

  If Port60Val = 2 Then
    { Press 1 to activate TSR functions }
    begin
      If Activated Then
        begin
          Sound(150);
          delay(10);
          nosound;
          delay(100);
          Sound(150);
          delay(10);
          nosound;
          Activated := False;
        end
      Else
        begin
          Sound(150);
          delay(10);
          nosound;
          Activated := True;
        end;
    end;

  If (Port60Val = 3) and Activated Then
    { Press 2 to (de)activate XP display }
    begin
      If XPDisplayActivated Then
        begin
          Sound(220);
          delay(10);
          nosound;
          delay(100);
          Sound(220);
          delay(10);
          nosound;
          XPDisplayActivated := False
        end
      Else
        begin
          Sound(220);
          delay(10);
          nosound;
          XPDisplayActivated := True
        end;
    end;

  If (Port60Val = 4) and Activated Then
    { Press 3 to (de)activate invincibility }
    begin
      If InvincibilityActivated Then
        begin
          Sound(330);
          delay(10);
          nosound;
          delay(100);
          Sound(330);
          delay(10);
          nosound;
          InvincibilityActivated := False
        end
      Else
        begin
          Sound(330);
          delay(10);
          nosound;
          InvincibilityActivated := True
        end;
    end;

  If (Port60Val = 5) and Activated Then
    { Press 4 to (de)activate shield invincibility }
    begin
      If ShieldInvincibilityActivated Then
        begin
          Sound(440);
          delay(10);
          nosound;
          delay(100);
          Sound(440);
          delay(10);
          nosound;
          ShieldInvincibilityActivated := False
        end
      Else
        begin
          Sound(440);
          delay(10);
          nosound;
          ShieldInvincibilityActivated := True
        end;
    end;

  If (Port60Val = 6) and Activated Then
    { Press 5 to (de)activate infinite magic }
    begin
      If InfiniteMagicActivated Then
        begin
          Sound(550);
          delay(10);
          nosound;
          delay(100);
          Sound(550);
          delay(10);
          nosound;
          InfiniteMagicActivated := False
        end
      Else
        begin
          Sound(550);
          delay(10);
          nosound;
          InfiniteMagicActivated := True
        end;
    end;

  If (Port60Val = 7) and Activated and (Mem[CS:$C9] = $8A) and (Mem[CS:$CA] = $A6) Then
    { Press 6 to add 1 key to inventory }
    begin
      Sound(660);
      delay(10);
      nosound;
      Inc(Mem[CS:$98]);
    end;

  If (Port60Val = 8) and Activated and (Mem[CS:$C9] = $8A) and (Mem[CS:$CA] = $A6) Then
    { Press 7 to add gold to inventory }
    begin
      Sound(770);
      delay(10);
      nosound;
      Mem[CS:$86] := 255;
      Mem[CS:$87] := 255;
    end;
end;

procedure timer_int(Flags, CS, IP, AX, BX, CX, DX, SI, DI, DS, ES, BP:Word); interrupt;
var
  currentXp1: byte;
  CurrentXp2: byte;
  i: byte;

begin
  If not Installed Then
    Begin
      GetIntVec($09, PInt09);
      SetIntVec($09, addr(kb_int));
      Installed := True;
    End;
  If (Mem[DS:$845] = $53) and (Mem[DS:$846] = $70) and (Mem[DS:$847] = $65) and (Mem[DS:$848] = $65)  Then
    If Installed and Activated Then
      Begin
        If XPDisplayActivated Then
          Begin
            CurrentXp1 := Mem[DS:$8E];
            CurrentXp2 := Mem[DS:$8F];
            for i := 0 to 25 do
              begin
                If i < Trunc(CurrentXp1 / 10) Then
                    begin
                    Mem[$A000:i] := $0f;
                    Mem[$A000:320 + i] := $0f;
                  end
                Else
                  begin
                    Mem[$A000:i] := 0;
                    Mem[$A000:320 + i] := 0;
                  end;
                If i < Trunc(CurrentXp2 / 10) Then
                  begin
                    Mem[$A000:640 + i] := $0f;
                    Mem[$A000:960 + i] := $0f;
                  end
                Else
                  begin
                    Mem[$A000:640 + i] := 0;
                    Mem[$A000:960 + i] := 0;
                  end;
              end;
          End;
        If InvincibilityActivated Then
          Begin
            Mem[DS:$90] := Mem[DS:$B2];
            Mem[DS:$91] := Mem[DS:$B3];
          End;

        If ShieldInvincibilityActivated Then
          Begin
            Mem[DS:$94] := Mem[DS:$96];
            Mem[DS:$95] := Mem[DS:$97];
          End;
        If InfiniteMagicActivated Then
          Begin
            Mem[DS:$AB] := Mem[DS:$B4];
            Mem[DS:$AC] := Mem[DS:$B5];
            Mem[DS:$AD] := Mem[DS:$B6];
            Mem[DS:$AE] := Mem[DS:$B7];
            Mem[DS:$AF] := Mem[DS:$B8];
            Mem[DS:$B0] := Mem[DS:$B9];
            Mem[DS:$B1] := Mem[DS:$BA];
          End;
      End;
end;

{$f-}

begin
  setintvec($1C, addr(timer_int));
  writeln('Zelijat TSR Loaded!');
  writeln('Hotkeys -');
  writeln(' 1: Activate/deactivate all functions');
  writeln(' 2: Toggle XP bars on/off');
  writeln(' 3: Toggle infinite health on/off');
  writeln(' 4: Toggle infinite shield health on/off');
  writeln(' 5: Toggle infinite magic on/off');
  writeln(' 6: Add 1 key to inventory');
  writeln(' 7: Add a little gold to inventory');
  writeln('');
  writeln('Enjoy! --jat, 2026');
  keep(0);
end.
