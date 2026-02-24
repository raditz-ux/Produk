import 'dart:io';

double tambah(double a, double b) => a + b;
double kurang(double a, double b) => a - b;
double kali(double a, double b) => a * b;
double bagi(double a, double b) => a / b;
double modulus(double a, double b) => a % b;

void main() {
  bool running = true;

  while (running) {
    print('\n=== MENU ARITMATIKA ===');
    print('1. Penjumlahan');
    print('2. Pengurangan');
    print('3. Perkalian');
    print('4. Pembagian');
    print('5. Modulus');
    print('6. Keluar');
    stdout.write('Pilih menu (1-6): ');
    
    String? inputMenu = stdin.readLineSync();

    if (inputMenu == '6') {
      print('Terima kasih! Program Radi sudah selesai.');
      running = false;
      break;
    }

    List<String> validMenu = ['1', '2', '3', '4', '5'];
    if (!validMenu.contains(inputMenu)) {
      print('Pilihan tidak valid, silakan coba lagi.');
      continue;
    }

    stdout.write('Masukkan angka pertama: ');
    double num1 = double.parse(stdin.readLineSync() ?? '0');
    stdout.write('Masukkan angka kedua: ');
    double num2 = double.parse(stdin.readLineSync() ?? '0');

    switch (inputMenu) {
      case '1':
        print('Hasil: $num1 + $num2 = ${tambah(num1, num2)}');
        break;
      case '2':
        print('Hasil: $num1 - $num2 = ${kurang(num1, num2)}');
        break;
      case '3':
        print('Hasil: $num1 * $num2 = ${kali(num1, num2)}');
        break;
      case '4':
        if (num2 == 0) {
          print('Kesalahan: Tidak bisa membagi dengan nol!');
        } else {
          print('Hasil: $num1 / $num2 = ${bagi(num1, num2)}');
        }
        break;
      case '5':
        print('Hasil: $num1 % $num2 = ${modulus(num1, num2)}');
        break;
    }
  }
}