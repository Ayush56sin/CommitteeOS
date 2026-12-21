import { Component, inject } from '@angular/core';
import { AbstractControl, FormBuilder, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../../services/auth.service';
import { NotificationService } from '../../../services/notification.service';

@Component({
  selector: 'app-register',
  standalone: false,
  templateUrl: './register.component.html',
  styleUrl: './register.component.css'
})
export class RegisterComponent {
  reveal = false;
  private fb = inject(FormBuilder);

  submitting = false;
  message = '';
  helpText = '';

  registerForm = this.fb.group({
    name: ['', [Validators.required, Validators.minLength(2), Validators.maxLength(255), Validators.pattern(/.*\S.*\S.*/)]],
    email: ['', [Validators.required, Validators.email, Validators.maxLength(254)]],
    password: ['', [Validators.required, Validators.minLength(8), (control: AbstractControl) =>
      new TextEncoder().encode(control.value || '').length > 72 || !control.value?.trim()
        ? { passwordFormat: true } : null]]
  });

  constructor(
    private authService: AuthService,
    private notificationService: NotificationService,
    private router: Router
  ) {}

  onSubmit(): void {
    if (this.submitting) return;
    if (this.registerForm.invalid) {
      this.registerForm.markAllAsTouched();
      return;
    }

    this.submitting = true;
    const payload = this.registerForm.getRawValue() as {
      name: string;
      email: string;
      password: string;
    };
    const normalizedRole = 'STUDENT'; // Force student role on the frontend
    
    this.authService.register({
      name: payload.name,
      email: payload.email,
      password: payload.password,
      role: normalizedRole
    }).subscribe({
      next: response => {
        this.submitting = false;
        if (response.data?.pendingReview) {
          this.message = 'Application submitted successfully. Your college needs to approve your account before you can sign in.';
          this.registerForm.reset();
          this.helpText = 'Contact your campus coordinator to confirm your enrollment.';
          return;
        }
        this.message = 'Registration successful. Please login.';
        this.helpText = '';
        this.notificationService.add({
          title: 'Registration Successful',
          message: this.message,
          level: 'success',
          actionRoute: '/auth/login'
        });
        setTimeout(() => this.router.navigate(['/auth/login']), 800);
      },
      error: (err) => {
        this.submitting = false;
        const errorMessage =
          err?.error?.error || err?.error?.message || err?.message || 'Registration failed.';
        const handled = this.mapFriendlyError(errorMessage);
        this.message = handled.message;
        this.helpText = handled.helpText;
        this.notificationService.add({
          title: 'Registration Failed',
          message: this.message,
          level: 'error',
          actionRoute: '/auth/register'
        });
      }
    });
  }

  private mapFriendlyError(errorMessage: string): { message: string; helpText: string } {
    const normalized = errorMessage.toLowerCase();

    if (normalized.includes('relation "login" does not exist') || normalized.includes('relation') && normalized.includes('does not exist')) {
      return {
        message: 'System not initialized. Contact admin or run DB setup.',
        helpText: ''
      };
    }

    if (normalized.includes('email already exists')) {
      return {
        message: 'This email is already registered. Please use a different email or login.',
        helpText: ''
      };
    }

    return {
      message: errorMessage,
      helpText: ''
    };
  }

}
