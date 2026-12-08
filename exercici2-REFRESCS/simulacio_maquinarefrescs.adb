with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Discrete_Random;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with def_monitor;
use def_monitor;

procedure Simulacio_MaquinaRefrescs is

	-- Algunes constants
   Max_Clients : constant Integer := 10;
   Max_Reposadors : constant Integer := 10;

   -- Generador aleatori de DELAYS
   package Random_Duration is new Ada.Numerics.Discrete_Random(Integer);
   Delay_Gen : Random_Duration.Generator;
   
   -- Generador aleatori de nombre de refrescs a consumir
   package Random_Consums is new Ada.Numerics.Discrete_Random(Integer);
   genConsums : Random_Consums.Generator;
   
   maquina : Maquina_Refrescs; -- Tipus definit a def_monitor

   -- TASCA CLIENTS ----------------------------------------------------------------------------------------------
   task type Client(nomCli : access String; nConsums : Integer);
   
   task body Client is
      clientsRestants : Integer; -- variable per assegurar la correctesa del print
   begin            
      if maquina.Get_numReposadorsActius = 0 then
         Put_Line(nomCli.all & " diu: No hi ha reposadors a la màquina, me'n vaig");
      else
         Put_Line(nomCli.all & " diu: Hola, avui faré" & 
                 Integer'Image(nConsums) & " consumicions");
         
         for I in 1 .. nConsums loop
            delay Duration(Random_Duration.Random(Delay_Gen) mod 3);   --- DELAY ALEATORI DE FINS A 3S PER CONSUMIR
            maquina.Agafar_Refresc(nomCli.all, I, nConsums);
         end loop;
      end if;

      maquina.Eliminar_Client(clientsRestants);
	  Put_Line(nomCli.all & " acaba i se'n va, queden" & 
                 Integer'Image(clientsRestants) & " clients >>>>>>>>>>");
   end Client;
   ---------------------------------------------------------------------------------------------------------------

   -- TASCA REPOSADORS -------------------------------------------------------------------------------------------
   task type Reponedor(Id : Integer);
   
   task body Reponedor is
      nRefrescsAfegits : Integer;
   begin
	  Put_Line("     El reposador" & Integer'Image(Id) & " comença a treballar");
   
      while maquina.Get_numClientsActius > 0 loop
         delay Duration(Random_Duration.Random(Delay_Gen) mod 4);    ----- DELAY ALEATORI DE FINS 4S PER REPOSAR
         maquina.Reposar(Id, nRefrescsAfegits);
      end loop;

      Put_Line("++++++++++ El reposador" & Integer'Image(Id) &
               " diu: No hi ha clients me’n vaig");
      
      maquina.Eliminar_Reposador;
      Put_Line("     El reposador" & Integer'Image(Id) & 
               " acaba i se'n va >>>>>>>>>>");
   end Reponedor;
   ---------------------------------------------------------------------------------------------------------------

   -- Variables necessaries
   Client_Count : Integer;
   Reponedor_Count : Integer;
   arrayNomClients : array (1..10) of access String := 
      (new String'("Aina"),
       new String'("Bernat"),
       new String'("Bel"),
       new String'("Albert"),
       new String'("Clara"),
       new String'("David"),
       new String'("Elena"),
       new String'("Felix"),
       new String'("Gemma"),
       new String'("Hugo"));
   
   type Client_Access is access Client;
   type Reponedor_Access is access Reponedor;
   
   Clients : array (1..Max_Clients) of Client_Access;
   Restockers : array (1..Max_Reposadors) of Reponedor_Access;

begin
   -- inicialització dels generadors (RESET)
   Random_Duration.Reset(Delay_Gen);
   Random_Consums.Reset(genConsums);
   
   -- Generar un nombre ALEATORI de CLIENTS i REPOSADORS
   Client_Count := Random_Consums.Random(genConsums) mod (Max_Clients + 1);
   Reponedor_Count := Random_Consums.Random(genConsums) mod (Max_Reposadors + 1);
   
   Put_Line("Simulació amb" & Integer'Image(Client_Count) & 
            " clients i" & Integer'Image(Reponedor_Count) & " Reposadors");
   
   maquina.Init(Reponedor_Count, Client_Count); 
   
   -- CREAR TASQUES DE REPOSADORS
   for I in 1..Reponedor_Count loop
      Restockers(I) := new Reponedor(I);
   end loop;
   
   -- CREAR TASQUES DE CLIENTS
   for I in 1..Client_Count loop
      Clients(I) := new Client(arrayNomClients(I), 
		 Random_Consums.Random(genConsums) mod (10 + 1));
   end loop;
   
   delay Duration(1.0); -- Petit delay d'inici (no és estrictament necessari)
   maquina.Set_Initialized; -- Marca que la simulació pot començar
   
end Simulacio_MaquinaRefrescs;