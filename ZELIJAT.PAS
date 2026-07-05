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

  If (Port60Val = 7) and Activated Then
    { Press 6 to add 1 key to inventory }
    begin
      Sound(660);
      delay(10);
      nosound;
      Inc(Mem[CS:$98]);
    end;

  If (Port60Val = 8) and Activated Then
    { Press 7 to add gold to inventory }
    begin
      Sound(770);
      delay(10);
      nosound;
      Inc(Mem[CS:$86]);
    end;

  If Installed and Activated and XPDisplayActivated Then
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
              Mem[$A000:i] := 255;
              Mem[$A000:320 + i] := 255;
            end;
          If i < Trunc(CurrentXp2 / 10) Then
            begin
              Mem[$A000:640 + i] := $0f;
              Mem[$A000:960 + i] := $0f;
            end
          Else
            begin
              Mem[$A000:640 + i] := 255;
              Mem[$A000:960 + i] := 255;
            end;
        end;
    End;

  If Installed and Activated and InvincibilityActivated Then
    Begin
      Mem[CS:$90] := Mem[CS:$B2];
      Mem[CS:$91] := Mem[CS:$B3];
    End;

  If Installed and Activated and ShieldInvincibilityActivated Then
    Begin
      Mem[CS:$94] := Mem[CS:$96];
      Mem[CS:$95] := Mem[CS:$97];
    End;

  If Installed and Activated and InfiniteMagicActivated Then
    Begin
      Mem[CS:$AB] := Mem[CS:$B4];
      Mem[CS:$AC] := Mem[CS:$B5];
      Mem[CS:$AD] := Mem[CS:$B6];
      Mem[CS:$AE] := Mem[CS:$B7];
      Mem[CS:$AF] := Mem[CS:$B8];
      Mem[CS:$B0] := Mem[CS:$B9];
      Mem[CS:$B1] := Mem[CS:$BA];
    End;

end;

procedure timer_int(Flags, CS, IP, AX, BX, CX, DX, SI, DI, DS, ES, BP:Word); interrupt;

begin
  If not Installed Then
    Begin
      GetIntVec($09, PInt09);
      SetIntVec($09, addr(kb_int));
      Installed := True;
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
