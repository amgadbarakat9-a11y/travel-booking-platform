import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { FormsModule } from '@angular/forms';
import { HttpClientModule } from '@angular/common/http';
import { AppRoutingModule }
from './app-routing.module';
import { AppComponent }
from './app.component';
import { FlightSearchComponent } from './components/flight-search/flight-
search.component';
import { HotelSearchComponent } from './components/hotel-search/hotel-
search.component';
@NgModule({
declarations: [
AppComponent,
FlightSearchComponent,
HotelSearchComponent
],
imports: [
BrowserModule,
AppRoutingModule,
FormsModule,
HttpClientModule
],
providers: [],
bootstrap: [AppComponent]
})
export class AppModule { }
import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { FlightSearchComponent } from './components/flight-search/flight-
search.component';
import { HotelSearchComponent } from './components/hotel-search/hotel-
search.component';
const routes: Routes = [
{ path: '',
redirectTo: '/flights', pathMatch: 'full' },
{ path: 'flights', component: FlightSearchComponent },
{ path: 'hotels', component: HotelSearchComponent },
];
@NgModule({
imports: [RouterModule.forRoot(routes)],exports: [RouterModule]
})
export class AppRoutingModule { }