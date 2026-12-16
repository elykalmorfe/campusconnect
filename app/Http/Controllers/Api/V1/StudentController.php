<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\StudentRequest;
use App\Http\Resources\StudentResource;
use App\Models\Student;
use Illuminate\Http\Request;

class StudentController extends Controller
{
    // GET /api/v1/students
    public function index(Request $request)
    {
        $query = Student::query();

        if ($request->filled('search')) {
            $search = $request->input('search');

            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('student_number', 'like', "%{$search}%")
                  ->orWhere('course', 'like', "%{$search}%");
            });
        }

        $perPage = min(
            max((int) $request->input('per_page', 10), 1),
            100
        );

        $students = $query->latest()->paginate($perPage);

        return response()->json([
            'data' => StudentResource::collection(
                $students->items()
            ),
            'total' => $students->total(),
            'current_page' => $students->currentPage(),
            'last_page' => $students->lastPage(),
            'per_page' => $students->perPage(),
        ]);
    }

    // POST /api/v1/students
    public function store(StudentRequest $request)
    {
        $student = Student::create($request->validated());

        return (new StudentResource($student))
            ->response()
            ->setStatusCode(201);
    }

    // GET /api/v1/students/{student}
    public function show(Student $student)
    {
        return new StudentResource($student);
    }

    // PUT /api/v1/students/{student}
    public function update(StudentRequest $request, Student $student)
    {
        $student->update($request->validated());

        return new StudentResource($student->refresh());
    }

    // DELETE /api/v1/students/{student}
    public function destroy(Student $student)
    {
        $student->delete();

        return response()->noContent();
    }
}
