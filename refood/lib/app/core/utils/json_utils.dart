/// Mengubah nilai JSON (num atau String angka) menjadi int. Laravel kadang mengirim angka sebagai String.
int toInt(dynamic v) => v is num ? v.toInt() : int.parse(v.toString());
