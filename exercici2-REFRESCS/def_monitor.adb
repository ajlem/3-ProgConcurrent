with Ada.Text_IO; use Ada.Text_IO;
package body def_monitor is

   Capacitat_Maquina : constant Integer := 10;

  protected body Maquina_Refrescs is
      procedure Init(numReponedors : in Integer; numClients : in Integer) is
      begin
		 numClientsActius := numClients;
		 numReposadorsActius := numReponedors;
         Put_Line("********** La màquina està preparada");
      end Init;

      entry Agafar_Refresc(nomClient : in String; numConsumicions : in Integer; totalAConsumir : in Integer)
         when Refrescs_Disponibles > 0 and Initialization_Done is
      begin
         Refrescs_Disponibles := Refrescs_Disponibles - 1;
         Put_Line("---------- " & nomClient & " agafa el refresc" & 
                 Integer'Image(numConsumicions) & " /" & 
                 Integer'Image(totalAConsumir) & " a la màquina en queden" &
                 Integer'Image(Refrescs_Disponibles));
      end Agafar_Refresc;

      procedure Set_Initialized is -- Assegura que estem llests per començar la simulació
      begin
         Initialization_Done := True;
      end Set_Initialized;

      entry Reposar(idReposador : in Integer; refrescsAfegits : out Integer)
		when Initialization_Done is
      begin
         refrescsAfegits := Capacitat_Maquina - Refrescs_Disponibles;
         if refrescsAfegits > 0 then
            Refrescs_Disponibles := Capacitat_Maquina;
            Put_Line("++++++++++ El reposador" & Integer'Image(idReposador) & 
                    " reposa" & Integer'Image(refrescsAfegits) & 
                    " refrescs, ara n'hi ha" & Integer'Image(Refrescs_Disponibles));
         end if;
      end Reposar;

      procedure Eliminar_Client(clientsRestants : out Integer) is
      begin
         numClientsActius := numClientsActius - 1;
         clientsRestants := numClientsActius; 
      end Eliminar_Client;

      procedure Eliminar_Reposador is
      begin
         numReposadorsActius := numReposadorsActius - 1;
      end Eliminar_Reposador;

		---------------------- GETTERS ------------------------
		
      function Get_numReposadorsActius return Integer is
      begin
         return numReposadorsActius;
      end Get_numReposadorsActius;

      function Get_numClientsActius return Integer is
      begin
         return numClientsActius;
      end Get_numClientsActius;
   end Maquina_Refrescs;

end def_monitor;
