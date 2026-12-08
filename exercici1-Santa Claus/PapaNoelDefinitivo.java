package papanoeldefinitivo;

import java.util.concurrent.Semaphore;

/**
 * Implementació del problema del Pare Noel, els 9 rens i els 6 elfs en pràctiques
 * Emprant només semàfors:
 *      - Semàfor per aixecar el Pare Noel (santaSem)
 * 
 *      - Semàfor contador (renoSem)
 *          Per quan TOTES les joguines estiguin llestes i passem  a necessitar els 9 rens 
 * 
 *      - Semàfor mutex per a la sala d'espera dels elfs (elfTex)
 *          S'activa quan hi ha ja 3 elfs acumulats a la variable (protegida per mutex) corresponent
 * 
 *      - Semàfor mutex per a protegir l'accés a les variables de la secció crítica (mutex)
 * @author Antoni
 */
public class PapaNoelDefinitivo {

    //Noms
    private static String[] nomElfs = new String[]{"Taleasin","Halafarin","Ailduin","Adamar","Galather","Estelar"};
    private static String[] nomRens = new String[]{"BLITZEN","DONDER","CUPID","COMET","VIXEN","PRANCER","DANCER","DASHER","RUDOLPH"};
    
    // Semàfors
    private static Semaphore santaSem = new Semaphore(0); //Semàfor para despertar al Pare Noel
    private static Semaphore renoSem = new Semaphore(0); //Semàfor que obtindrà 9 permisos quan estiguin les joguines i els rens ja no estiguin pastant
    private static Semaphore elfTex = new Semaphore(1); //Semàfor mutex per la variable elfosConDudas
    private static Semaphore mutex = new Semaphore(1); // Mutex general, compartit entre tots els processos, per la secció crítica

    // Comptadors (variables per la SECCIÓ CRÍTICA)
    private static int elfosConDudas = 0;
    private static int elfosQueHanAcabado = 0;
    private static int rensAlimentats = 0;
    private static int rensEnganxats = 0;
    
    //Variables finals
    private static final int NUM_RENOS = 9;
    private static final int NUM_ELFOS = 6;
    private static final int NUMJOGUINES = 3;

    public static void main(String[] args) { // Crear i iniciar els fils de Santa, els elfs i els rens 
        new Thread(new Santa()).start();

        for (int i = 0; i < NUM_ELFOS; i++) { //Elfs
            new Thread(new Elf(i)).start();
        }

        for (int i = 0; i < NUM_RENOS; i++) { //Rens
            new Thread(new Ren(i)).start();
        }
    }

    static class Santa implements Runnable {
        @Override
        public void run() {
            System.out.println("-------> El Pare Noel diu: Estic despert però me'n torn a jeure");

            try {
                while (true) {
                    santaSem.acquire();  // Espera fins que algun grup de 3 elfs o tots els rens l'avisin
                    mutex.acquire();

                    if (elfosQueHanAcabado == NUM_ELFOS) {
                        System.out.println("-------> Pare Noel diu: Les joguines estan llestes. I Els rens?");    
                        if (rensAlimentats == NUM_RENOS) {
                            System.out.println("-------> Pare Noel diu: Enganxaré els rens i partiré");
                            for (int r = 0; r < NUM_RENOS; r++) {
                                renoSem.release(); // Permet que els rens es preparin per al trineu
                            }
                            mutex.release();
                            santaSem.acquire();
                            System.out.println("-------> El Pare Noel ha enganxat els rens, ha carregat les joguines i se'n va");
                            System.out.println("SIMULACIÓ ACABADA");
                            break; // Forzar fin del while(true)
                        }
                    } else if (elfosConDudas == 3) {
                        System.out.println("-------> El Pare Noel diu: Atendré els dubtes d'aquests 3");
                        // sleep?
                        System.out.println("-------> El Pare Noel diu: Estic cansat me'n torn a jeure");
                    }

                    mutex.release();
                }
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }

    static class Elf implements Runnable {
        private int id;
        private String nomElf;

        public Elf(int id) {
            this.id = id;
            this.nomElf = nomElfs[id];
        }

        @Override
        public void run() {
            System.out.println("Hola, som l'elf " + nomElf + " construiré " + NUMJOGUINES + " joguines");

            try {
                for (int i = 1; i <= NUMJOGUINES; i++) {
                    Thread.sleep((long) (Math.random() * 500)); // Hace como que trabaja
                    System.out.println(nomElf + " diu: tinc dubtes amb la joguina " + i);

                    elfTex.acquire(); // Mutex sala de espera, si son 3 bloquea, si no se acaba liberando
                    mutex.acquire();
                    elfosConDudas++;
                    if (elfosConDudas == 3) {
                        System.out.println(nomElf + " diu: Som 3 que tenim dubtes, PARE NOEEEEEL!");
                        santaSem.release(); // Desperta al Pare Noel quan són 3 elfs
                    } else {
                        elfTex.release(); // Deixa que un altre elf es pugui afegir a la sala d'espera
                    }
                    mutex.release();

                    Thread.sleep((long) (Math.random() * 1000)); // Simula el temps que tarda en resoldre el dubte

                    mutex.acquire();
                    elfosConDudas--;
                    if (elfosConDudas == 0) {
                        elfTex.release(); // Deixa que un altre grup d'elfs pugui demanar ajuda
                    }
                    mutex.release();

                    System.out.println(nomElf + " diu: Construeixo la joguina amb ajuda");
                }

                System.out.println("L'elf " + nomElf + " ha fet les seves joguines i acaba <---------");

                mutex.acquire();
                elfosQueHanAcabado++;
                if (elfosQueHanAcabado == NUM_ELFOS) {
                    System.out.println(nomElf + " diu: Som el darrer avisaré al Pare Noel");
                    santaSem.release(); // Desperta al Pare Noel quan tots els elfs han acabat les seves joguines
                }
                mutex.release();

            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }

    static class Ren implements Runnable {
        private int id;
        private String nomRen;

        public Ren(int id) {
            this.id = id;
            this.nomRen = nomRens[id];
        }

        @Override
        public void run() {
            System.out.println("\t " + nomRen + " se'n va a pasturar");

            try {
                Thread.sleep((long) (Math.random() * 3000)); // Simula pastura

                mutex.acquire();
                rensAlimentats++;
                System.out.println("\t El ren " + nomRen + " arriba, " + rensAlimentats);
                if (rensAlimentats == NUM_RENOS) {
                    System.out.println("\t El ren " + nomRen + " diu: Som el darrer en voler podem partir");
                    santaSem.release(); // Desperta al Pare Noel quan tots els rens han arribat
                }
                mutex.release();

                renoSem.acquire(); // Espera a ser enganxat al trineu pel Pare Noel
                
                mutex.acquire();
                rensEnganxats++;
                System.out.println("\t El ren " + nomRen + " està enganxat al trineu");
                if (rensEnganxats == NUM_RENOS) {
                    santaSem.release(); // Desperta al Pare Noel quan tots els rens han arribat
                }
                mutex.release();
                

            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
    }
    
}
