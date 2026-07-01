import 'package:flutter/material.dart';
import 'package:pertemuan_12/db_helper.dart';
import 'package:pertemuan_12/mainPage.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
bool isLogin = true;
  //controllers
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _konfirmasi_password = TextEditingController();
  @override
  void dispose(){
    _username.dispose();
    _password.dispose();
    _konfirmasi_password.dispose();
    super.dispose();
  }
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(   // ⬅️ TAMBAHAN BARU
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              Image.asset('images/Banners1.png'),
              SizedBox(height: 50,),
              TextField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: 'Username',
                  icon: Icon(Icons.person),
                ),
              ),
              SizedBox(height: 25,),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  icon: Icon(Icons.lock),
                ),
              ),
              if(isLogin==false)...[
                SizedBox(height: 25,),
                TextField(
                  controller:_konfirmasi_password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Password',
                    icon: Icon(Icons.lock),
                  ),
                ),
              ],
              SizedBox(height: 32,),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.black,
                ),
                child: Text(isLogin?'Login':'Registrasi'),
                onPressed: () async{
                  DbHelper _db = DbHelper();
                  if (isLogin) {
                    //Logika untuk login:
                    bool loginSukses = await _db.checkLogin(_username.text, _password.text);
                    if (loginSukses) {
                    //masuk ke halaman pertama 
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>const MainPage()));
                    } else{
                    //tampilkan pesan username/password salah
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Username atau password salah!'),
                        backgroundColor: Colors.redAccent,
                        duration: Duration(seconds: 3),
                      ),
                    );
                    }
                  } else {
                    //Logika untuk registrasi:
                    if (_password.text==_konfirmasi_password.text&&_username.text.isNotEmpty) {
                      await _db.register(_username.text, _password.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Registrasi Berhasil! Anda Sudah Bisa Login'),
                        backgroundColor: Colors.blue,
                        duration: Duration(seconds: 3),
                      )
                    );
                    //Kembali ke Mode Login
                    setState(() {
                      isLogin=true;
                    });
                      
                    } else {
                       //tampilkan pesan username/password salah
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Registrasi Gagal! Coba Lagi'),
                        backgroundColor: Colors.redAccent,
                        duration: Duration(seconds: 3),
                      ),
                    );
                    }

                  }
                },
              ),
          
              SizedBox(height: 25,),
              TextButton(
                onPressed: () {
                  setState(() {
                   isLogin=!isLogin; 
                  });
                },
                child: Text(
                  isLogin
                  ? 'Belum punya akun? Daftar'
                  : 'Sudah punya akun? Masuk'
                ),
              )
            ],
          ),
        ),
      ),  //  Penutup SingleChildScrollView
    );
  }
}