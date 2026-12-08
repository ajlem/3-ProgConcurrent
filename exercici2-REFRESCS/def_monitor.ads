package def_monitor is

	protected type Maquina_Refrescs is
      procedure Init(numReponedors : in Integer; numClients : in Integer);
      entry Agafar_Refresc(nomClient : in String; numConsumicions : in Integer; totalAConsumir : in Integer); 
      entry Reposar(idReposador : in Integer; refrescsAfegits : out Integer);
      procedure Eliminar_Client(clientsRestants : out Integer);
      procedure Eliminar_Reposador;
      function Get_numReposadorsActius return Integer;
      function Get_numClientsActius return Integer;
      procedure Set_Initialized;
      
   private
      Refrescs_Disponibles : Integer := 0;
      numClientsActius : Integer := 0;
      numReposadorsActius : Integer := 0;
      Initialization_Done : Boolean := False;
   end Maquina_Refrescs;

end def_monitor;
