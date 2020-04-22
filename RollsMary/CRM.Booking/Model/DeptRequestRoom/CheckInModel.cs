using Microstar.Navigator.MvvmSharp;
using System;

namespace CRM.Booking.Model {
    public class CheckInModel : MvvmObserver {
        private DateTime __bookDate;
        public DateTime BookDate {
            get { return __bookDate; }
            set { this.SetValue(ref __bookDate, value); }
        }

        private string __currCode;
        public string CurrCode {
            get { return __currCode; }
            set { this.SetValue(ref __currCode, value); }
        }

        private decimal __cost;
        public decimal Cost {
            get { return __cost; }
            set { this.SetValue(ref __cost, value); }
        }

        private decimal __price;
        public decimal Price {
            get { return __price; }
            set {
                this.SetValue(ref __price, value);
                this.NotifyPropertyChanged(nameof(TotalAmount));
            }
        }

        private decimal __breakfastPrice;
        public decimal BreakfastPrice {
            get { return __breakfastPrice; }
            set {
                this.SetValue(ref __breakfastPrice, value);
                this.NotifyPropertyChanged(nameof(TotalAmount));
            }
        }

        private decimal __extraBedPrice;
        public decimal ExtraBedPrice {
            get { return __extraBedPrice; }
            set { this.SetValue(ref __extraBedPrice, value); }
        }

        public decimal TotalAmount => this.Price + this.BreakfastPrice;
    }
}
