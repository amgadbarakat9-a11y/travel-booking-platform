import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';
export interface Flight {
id: number;
flightNumber: string;
airline: string;
origin: string;
destination: string;
departureTime: string;
arrivalTime: string;
price: number;
seatsAvailable: number;
cabinClass: string;
}
export interface Hotel {
id: number;
name: string;
city: string;
address: string;
starRating: number;
pricePerNight: number;
totalPrice: number;
roomsAvailable: number;
}export interface SearchResponse<T> {
results: T[];
count: number;
searchedAt: string;
}
@Injectable({
providedIn: 'root'
})
export class SearchService {
private readonly baseUrl = environment.apiUrl;
constructor(private http: HttpClient) {}
searchFlights(params: {
origin: string;
destination: string;
departDate: string;
passengers: number;
cabinClass?: string;
}): Observable<SearchResponse<Flight>> {
const httpParams = new HttpParams()
.set('origin',
params.origin)
.set('destination', params.destination)
.set('departDate', params.departDate)
.set('passengers', params.passengers.toString())
.set('cabinClass', params.cabinClass || 'Economy');
return this.http.get<SearchResponse<Flight>>(
`${this.baseUrl}/api/search/flights`,
{ params: httpParams }
);
}
searchHotels(params: {
city: string;
checkIn: string;
checkOut: string;
guests: number;
rooms?: number;
maxPricePerNight?: number;
}): Observable<SearchResponse<Hotel>> {
let httpParams = new HttpParams()
.set('city',
params.city)
.set('checkIn', params.checkIn)
.set('checkOut', params.checkOut)
.set('guests', params.guests.toString())
.set('rooms', (params.rooms || 1).toString());
if (params.maxPricePerNight) {
httpParams = httpParams.set('maxPricePerNight',
params.maxPricePerNight.toString());
}
return this.http.get<SearchResponse<Hotel>>(
`${this.baseUrl}/api/search/hotels`,
{ params: httpParams }
);
}
}