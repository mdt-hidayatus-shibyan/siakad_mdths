<?php

namespace App\Models\Ujian;

use App\Models\Murid;
use App\Models\Ruangan;
use App\Models\TahunPelajaran;
use App\Models\User;
use App\Models\Ustadz;
use Illuminate\Database\Eloquent\Model;

class CatatanKenaikan extends Model
{
    protected $table = 'catatan_kenaikans';

    protected $fillable = [
        'tahun_pelajaran_id',
        'ruangan_id',
        'murid_id',
        'catatan',
        'ustadz_id',
        'diinput_oleh',
    ];

    public function tahunPelajaran()
    {
        return $this->belongsTo(TahunPelajaran::class);
    }

    public function ruangan()
    {
        return $this->belongsTo(Ruangan::class);
    }

    public function murid()
    {
        return $this->belongsTo(Murid::class);
    }

    public function ustadz()
    {
        return $this->belongsTo(Ustadz::class);
    }

    public function penginput()
    {
        return $this->belongsTo(User::class, 'diinput_oleh');
    }
}
