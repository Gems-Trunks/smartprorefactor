<?php

namespace App\Http\Controllers;

use App\Models\Document;
use Illuminate\Http\Request;

class CommentsController extends Controller
{
    //
    public function index(Document $document)
    {
        $comments = $document->comments()
            ->with('commentable.roles') // load user + roles-nya
            ->latest()
            ->get()
            ->map(fn ($c) => [
                'author' => $c->commentable->name ?? 'Unknown',
                'role' => $c->commentable?->getRoleNames()->first() ?? 'non_staff',
                'comment' => $c->comment,
                'created_at' => $c->created_at->diffForHumans(),
            ]);

        return response()->json(['comments' => $comments]);
    }

    public function store(Request $request, Document $document)
    {
        if (! $request->user()->hasAnyRole(['staff', 'non_staff'])) {
            return response()->json([
                'message' => 'Anda tidak memiliki izin untuk memberikan komentar.',
            ], 403);
        }

        $request->validate(['comment' => 'required|string|max:1000']);

        $comment = $document->comments()->create([
            'comment' => $request->comment,
            'commentable_id' => $request->user()->id,
            'commentable_type' => get_class($request->user()),
        ]);

        return response()->json([
            'author' => $request->user()->name,
            'role' => $request->user()->getRoleNames()->first() ?? 'non_staff',
            'comment' => $comment->comment,
            'count' => $document->comments()->count(),
        ]);
    }
}
