<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Comment extends Model
{
    //
    use HasFactory;

    protected $table = 'comments';

    protected $fillable = ['id_document', 'comment', 'commentable_id', 'commentable_type'];

    public function commentable()
    {
        return $this->morphTo();
    }

    public function document()
    {
        return $this->belongsTo(Document::class, 'id_document');
    }

  
}
