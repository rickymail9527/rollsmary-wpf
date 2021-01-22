using RollsMary.Share.Models;
using System;
using System.ComponentModel;

namespace CRM.DataTests.Model.Booking {

    public class UcAirTicketRouteModel : INotifyPropertyChanged {

        public UcAirTicketRouteModel() {
            RowID = 0;
            wTakeOffDt = wArrivalDt = DateTime.MinValue;
            wStatus = 'A';
            wClassCd = wAirline = wPNRNo = wArrivalTerminal = wDepartureTerminal = wDepartFlightNo = string.Empty;
        }

        public long RowID { get; set; }

        private Option __SelectedArrivalAirport;

        public Option SelectedArrivalAirport {
            get { return __SelectedArrivalAirport; }
            set {
                __SelectedArrivalAirport = value;
                if (value != null && !string.IsNullOrEmpty(value.Key)) {
                    wArrivalAirportRid = Int64.Parse(value.Key);
                } else
                    wArrivalAirportRid = 0;
            }
        }

        private Option __SelectedDepartureAirport;

        public Option SelectedDepartureAirport {
            get { return __SelectedDepartureAirport; }
            set {
                __SelectedDepartureAirport = value;
                wDepartureAirportRid = string.IsNullOrWhiteSpace(value?.Key) ? 0 : long.Parse(value.Key);
            }
        }

        private Option __SelectedAirline;

        public Option SelectedAirline {
            get { return __SelectedAirline; }
            set {
                __SelectedAirline = value;
                wAirline = string.IsNullOrWhiteSpace(value?.Key) ? string.Empty : value.Key;
            }
        }

        public string wType { get; set; }
        public long wTypeRid { get; set; } //Reference Rid, Booking or Passenger
        public int wLine { get; set; }
        public string wAirline { get; set; }
        private string __wClassCd;

        public string wClassCd {
            get { return __wClassCd; }
            set { __wClassCd = value; }
        }

        public char wIsReturn { get; set; }
        public string wDepartFlightNo { get; set; }
        public long wDepartureAirportRid { get; set; }
        public long wArrivalAirportRid { get; set; }
        public string wDepartureTerminal { get; set; }
        public string wArrivalTerminal { get; set; }
        public DateTime wTakeOffDt { get; set; }
        public DateTime wArrivalDt { get; set; }
        public char wStatus { get; set; }
        public DateTime wUpdDt { get; set; }
        public long wUpdBy { get; set; }
        public char wIsWaiting { get; set; }
        public DateTime wExpiryDt { get; set; }
        public bool IsWtAndExpiryDtVisible { get; set; }
        public bool IsExpiryDtVisible { get; set; }
        public bool IsWtAndExpiryDtEnable { get; set; }

        // useless items
        public string wPNRNo { get; set; }

        public string wFlightType { get; set; }

        public bool IsVisibleDeleteBtn { get; set; }
        public bool IsEnableReturnBtn { get; set; }

        public string DepartureAirportName { get; set; }
        public string ArrivalAirportName { get; set; }
        public string AirlineName { get; set; }

        private bool __isDestination;
        public bool IsDestination {
            get { return __isDestination; }
            set {
                __isDestination = value;
                this.NotifyPropertyChanged(nameof(IsDestination));
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void NotifyPropertyChanged(string propertyName) {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}