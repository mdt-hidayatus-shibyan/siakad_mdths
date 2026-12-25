<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class SendOtpRegisterWaliMail extends Mailable
{
    use Queueable, SerializesModels;

    public string $namaWali;
    public string $otpCode;
    public int $expiredMinutes;

    /**
     * Create a new message instance.
     */
    public function __construct(string $namaWali, string $otpCode, int $expiredMinutes = 15)
    {
        $this->namaWali = $namaWali;
        $this->otpCode = $otpCode;
        $this->expiredMinutes = $expiredMinutes;
    }

    /**
     * Get the message envelope.
     */
    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Kode OTP Aktivasi Akun Wali Murid - MDT Hidayatus Shibyan',
        );
    }

    /**
     * Get the message content definition.
     */
    public function content(): Content
    {
        return new Content(
            view: 'emails.otp_register_wali',
        );
    }

    /**
     * Get the attachments for the message.
     *
     * @return array<int, \Illuminate\Mail\Mailables\Attachment>
     */
    public function attachments(): array
    {
        return [];
    }
}
