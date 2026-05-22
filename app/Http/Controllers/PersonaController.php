<?php

namespace App\Http\Controllers;

use App\Models\Persona;
use Illuminate\Http\Request;

class PersonaController extends Controller
{
    public function index()
    {
        return response()->json(Persona::all());
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'nombre' => ['required', 'string', 'max:255'],
            'apellido' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'email', 'max:255', 'unique:personas,email'],
        ]);

        $persona = Persona::create($data);

        return response()->json($persona, 201);
    }

    public function show(Persona $persona)
    {
        return response()->json($persona);
    }

    public function update(Request $request, Persona $persona)
    {
        $data = $request->validate([
            'nombre' => ['sometimes', 'string', 'max:255'],
            'apellido' => ['sometimes', 'string', 'max:255'],
            'email' => ['sometimes', 'string', 'email', 'max:255', 'unique:personas,email,' . $persona->id],
        ]);

        $persona->update($data);

        return response()->json($persona);
    }

    public function destroy(Persona $persona)
    {
        $persona->delete();

        return response()->json(null, 204);
    }
}
