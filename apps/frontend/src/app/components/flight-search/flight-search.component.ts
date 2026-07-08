import { Component } from '@angular/core';
import { SearchService, Flight } from '../../services/search.service';
@Component({
selector: 'app-flight-search',
templateUrl: './flight-search.component.html',
styleUrls: ['./flight-search.component.css']
})
export class FlightSearchComponent {
// Form values
origin
= '';
destination = '';
departDate = '';
passengers = 1;
cabinClass = 'Economy';
// State
flights: Flight[] = [];
loading = false;
error
= '';
searched = false;
constructor(private searchService: SearchService) {}
search(): void {
if (!this.origin || !this.destination || !this.departDate) {
this.error = '‫يرجى‬ ‫ملء‬ ‫جميع‬ ‫الحقول‬ ‫;'المطلوبة‬
return;
}this.loading = true;
this.error
= '';
this.searched = false;
this.searchService.searchFlights({
origin:
this.origin,
destination: this.destination,
departDate: this.departDate,
passengers: this.passengers,
cabinClass: this.cabinClass
}).subscribe({
next: (response) => {
this.flights = response.results;
this.loading = false;
this.searched = true;
},
error: (err) => {
console.error('Search error:', err);
this.error
= '‫حدث‬ ‫خطأ‬ ‫أثناء‬ ‫البحث‬. ‫يرجى‬ ‫المحاولة‬ ‫مرة‬ ‫أخرى‬.';
this.loading = false;
}
});
}
}
<!-- flight-search.component.html -->
<div class='search-container'>
<h2>‫البحث‬ ‫عن‬ ‫<رحالت‬/h2>
<div class='search-form'>
<div class='form-row'>
<input [(ngModel)]='origin'
placeholder='‫من‬ (‫مثال‬: DXB)'
class='form-input' />
<input [(ngModel)]='destination'
placeholder='‫إلى‬ (‫مثال‬: CAI)'
class='form-input' />
</div>
<div class='form-row'>
<input [(ngModel)]='departDate'
type='date'
class='form-input' />
<input [(ngModel)]='passengers'
type='number' min='1' max='9'
class='form-input'
placeholder='‫عدد‬ ‫'المسافرين‬ />
<select [(ngModel)]='cabinClass' class='form-input'><option value='Economy'>‫<اقتصادية‬/option>
<option value='Business'>‫<أعمال‬/option>
<option value='First'>‫<أولى‬/option>
</select>
</div>
<button (click)='search()' [disabled]='loading' class='search-btn'>
{{ loading ? '‫جاري‬ ‫البحث‬...' : '‫'بحث‬ }}
</button>
</div>
<!-- Error Message -->
<div *ngIf='error' class='error-msg'>{{ error }}</div>
<!-- Loading -->
<div *ngIf='loading' class='loading'>‫جاري‬ ‫البحث‬ ‫عن‬ ‫الرحالت‬...</div>
<!-- No Results -->
<div *ngIf='searched && flights.length === 0 && !loading' class='no-results'>
‫ال‬ ‫توجد‬ ‫رحالت‬ ‫متاحة‬ ‫للمعايير‬ ‫المحددة‬
</div>
<!-- Results -->
<div *ngIf='flights.length > 0' class='results'>
<h3>{{ flights.length }} ‫رحلة‬ ‫<متاحة‬/h3>
<div *ngFor='let flight of flights' class='flight-card'>
<div class='flight-info'>
<span class='airline'>{{ flight.airline }}</span>
<span class='flight-number'>{{ flight.flightNumber }}</span>
</div>
<div class='route'>
<span>{{ flight.origin }}</span>
<span class='arrow'>→</span>
<span>{{ flight.destination }}</span>
</div>
<div class='times'>
<span>{{ flight.departureTime | date:'HH:mm' }}</span>
<span> - </span>
<span>{{ flight.arrivalTime | date:'HH:mm' }}</span>
</div>
<div class='seats'>{{ flight.seatsAvailable }} ‫مقعد‬ ‫<متاح‬/div>
<div class='price'>{{ flight.price | currency:'USD' }}</div>
<button class='book-btn'>‫احجز‬ ‫<اآلن‬/button>
</div>
</div>
</div>