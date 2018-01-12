using Microstar.Navigator.MvvmSharp;
using System;

namespace CRM.Booking.Model {
    public class SpecialDayModel : MvvmObserver {
        public int RowId { get; set; }
        public string Code { get; set; }

        private string __title;
        public string Title {
            get { return __title; }
            set { SetValue(ref __title, value); }
        }

        private string __color;
        public string Color {
            get { return __color; }
            set { SetValue(ref __color, value); }
        }

        private DateTime __date;
        public DateTime Date {
            get { return __date.Date; }
            set { SetValue(ref __date, value.Date); }
        }
    }
}
