using Microstar.Navigator.MvvmSharp;
using System;

namespace CRM.Booking.Model {
    public class SpecialDayModel : MvvmObserver {
        private string __title;
        public string Title {
            get { return __title; }
            set { this.SetValue(ref __title, value); }
        }

        private string __color;
        public string Color {
            get { return __color; }
            set { this.SetValue(ref __color, value); }
        }

        private DateTime __date;
        public DateTime Date {
            get { return __date.Date; }
            set { this.SetValue(ref __date, value.Date); }
        }
    }
}
