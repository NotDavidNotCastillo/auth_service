import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthResult{
  final bool success;
  final String? message;
  final User? user;
  final List<FieldError> errors;
  
  AuthResult({
    required this.success,
    this.message,
    this.user,
    this.errors = const [],
  });
}

class FieldError{
  final String field;
  final String message;

  FieldError({required this.field, required this.message});
}

class AuthService{
  //Cambia esta URL por la de tu backend/api
  static const String baseUrl = 'http://localhost:3000/api';
  // static const string baseUrl = 'localhost:3000/api'; // Para IOS
  // static const string baseUrl = 'https://TU_IP:3000'; // Para DISPOSITIVOS REALES

  static const Map<String, String> _headers ={
    'Content-Type': 'application/json',
  };

  //Registrar un nuevo usuario
  static Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    String role = 'user',
    bool isActive = true,
  }) async {
    try{
      final response = await http.post(

        Uri.parse('$baseUrl/auth/register'),
        headers: _headers,
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'role': role,
          'isActive': isActive
        }),
      )
      .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201){
        return AuthResult(
          success: true,
          message: data['message'],
          user: User.formJson(data['user']),
        );
      } else if (response.statusCode == 400 || response.statusCode == 422){
        //Error de validacion
        List<FieldError> fieldErrors = [];
        if (data['errors'] != null){
          fieldErrors = (data['errors'] as List)
            .map((e) => FieldError(field: e['field'], 
          message: e['message'])).toList();
        }
        return AuthResult( //Error general
          success: false,
          message: data['message'],
          errors: fieldErrors,
        );
      } else {
        return AuthResult( //Error inesperado
          success: false,
          message: data['message'] ?? 'Error desconocido',
        );
      }      
    }catch(e){
      return AuthResult(
        success: false,
        message: 'Error de conexión: verifica que el servidor esté activo.',
      );
    }
  }


  //Inicia sesion con email y password
  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try{
      final response = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: _headers,
          body: jsonEncode({
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201){
        // Login exitoso = la Api devuelve el usuairo directamente
        // Ajusta segun la respuesta real de tu API
        if (data['user'] != null){
          return AuthResult(
            success: true,
            message: 'Bienvenido',
            user: User.formJson(data['user']),
          );
        } else {
          //Si la respuesta no incluye 'user', construimos uno basico
          return AuthResult(
            success: true, 
            message: 'Login exitoso',
            user: User(
              id: '',
              username: email.split('@')[0], //Usamos la parte antes del @ como username
              email: email,
              role: 'user',
              isActive: true,
              createdAt: '',
              updatedAt: '',
            ),
          );
        }
      } else if (response.statusCode == 401){
        return AuthResult(
          success: false,
          message: data['message'] ?? 'Credenciales invalidas', 
        );
      } else {
        return AuthResult( //Error inesperado
          success: false,
          message: data['message'] ?? 'Error al iniciar sesion',
        ); 
      }
    } catch(e){
      return AuthResult(
        success: false,
        message: 'Error de conexión: verifica que el servidor esté activo.',
      );
    }
  }
}
