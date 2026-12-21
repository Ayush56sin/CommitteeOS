import { ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { HttpClientTestingModule } from '@angular/common/http/testing';
import { RouterTestingModule } from '@angular/router/testing';

import { RegisterComponent } from './register.component';

describe('RegisterComponent', () => {
  let component: RegisterComponent;
  let fixture: ComponentFixture<RegisterComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [RegisterComponent],
      imports: [HttpClientTestingModule, RouterTestingModule],
      schemas: [NO_ERRORS_SCHEMA]
    })
    .compileComponents();

    fixture = TestBed.createComponent(RegisterComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('checks password length in characters and bytes', () => {
    const password = component.registerForm.controls.password;
    password.setValue('Seven12');
    expect(password.invalid).toBeTrue();
    password.setValue('Eight!23');
    expect(password.valid).toBeTrue();
    password.setValue(String.fromCharCode(233).repeat(37));
    expect(password.invalid).toBeTrue();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});



