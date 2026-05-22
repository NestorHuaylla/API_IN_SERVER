<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\PersonalAccessToken;

class AuthController extends Controller
{
    public function register (Request $request){
        $data = $request->validate([
        'name' => ['required', 'string', 'max:277'],
        'email' => ['required', 'string', 'email', 'max:277','unique:users,email'],
        'password' => ['required', 'string', 'min:8'],

        ]);
        $user = User::create($data);
        $token = $user->createToken('auth_token')->plainTextToken;
        return response()->json([
            'user'=>$user,
            'token'=>$token,
        ], 201);
    }
    public function login (Request $request){
        if ($request->bearerToken()) {
            $accessToken = PersonalAccessToken::findToken($request->bearerToken());

            if (! $accessToken || ! $accessToken->tokenable instanceof User) {
                return response()->json(['message' => 'TOKEN INVALIDO'], 401);
            }

            return response()->json([
                'user' => $accessToken->tokenable,
                'message' => 'TOKEN VALIDO',
            ]);
        }

        $data = $request->validate([
            'email' => ['required', 'string', 'email', 'max:277'],
            'password' => ['required', 'string'],
        ]);
        $user = User::where('email', $data['email'])->first();
        if (!$user || !Hash::check($data['password'], $user->password)) {
            return response()->json(['message' => 'CREDENCIALES INVALIDAS'], 401);
        }
        $token = $user->createToken('auth_token')->plainTextToken;
        return response()->json([
            'user' => $user,
            'token' => $token,
        ]);
    }
    public function logout(Request $request){
        $request->user()->currentAccessToken()->delete();
        return response()->json(['message' => 'SESION CERRADA']);
    }
}
