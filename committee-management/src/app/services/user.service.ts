import { environment } from '../../environments/environment';
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, map } from 'rxjs';
import { User } from '../models/user.model';
import { ApiResponse } from '../models/auth.model';

@Injectable({
  providedIn: 'root'
})
export class UserService {
  private readonly apiUrl = `${environment.apiUrl}/users`;

  constructor(private http: HttpClient) {}

  getUsers(): Observable<User[]> {
    return this.http.get<ApiResponse<unknown[]>>(this.apiUrl).pipe(
      map((res) => (res.data || []).map((item) => this.mapUser(item)))
    );
  }

  getUserById(id: number): Observable<User> {
    return this.http.get<ApiResponse<unknown>>(`${this.apiUrl}/${id}`).pipe(
      map((res) => this.mapUser(res.data))
    );
  }

  createFaculty(payload: any): Observable<any> {
    return this.http.post<ApiResponse<any>>(`${environment.apiUrl}/admin/faculty/create`, payload);
  }

  review(id: number, decision: 'APPROVE' | 'REJECT') {
    return this.http.patch<ApiResponse<string>>(environment.apiUrl + '/admin/students/' + id + '/review', { decision });
  }

  private mapUser(raw: unknown): User {
    const data = (raw || {}) as {
      userId?: number;
      accountStatus?: string;
      id?: number;
      name?: string;
      login?: { email?: string; role?: string; loginId?: number };
    };

    return {
      id: data.userId ?? data.id,
      accountStatus: data.accountStatus || 'ACTIVE',
      name: data.name || '',
      email: data.login?.email,
      role: data.login?.role,
      loginId: data.login?.loginId
    };
  }
}
