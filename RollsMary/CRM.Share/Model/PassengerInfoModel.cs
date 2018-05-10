using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;

namespace CRM.Share.Model {

    public class PassengerInfoModel : INotifyPropertyChanged {
        public long RowID { get; set; }

        public long wBookingRid { get; set; }

        public long wCheckInServiceBookingRid { get; set; }

        public long wAirTicketGroupBookingRid { get; set; }

        public long wAirTicketBookingRid { get; set; }

        public string wContactNo1 { get; set; }

        public string wContactNo2 { get; set; }

        public string wContactNo3 { get; set; }

        public string wClientTicketNo { get; set; }

        public string wAirlineId { get; set; }

        public string wDepartFlightNo { get; set; }

        public DateTime wTakeOffDt { get; set; }

        public long CasinoCardId { get; set; }

        public string wDestination { get; set; }

        public int wBaggageWeight { get; set; }

        public long wPrivatePlaneBookingId { get; set; }

        public long wClientBookingId { get; set; }

        public long wRequesterAcc { get; set; }

        public long wPersonRid { get; set; }

        public long wPersonTravelDocRid { get; set; }

        public string wTravelDocumentName { get; set; }

        public string wEnglishNamePinyin { get; set; }

        public string wRoleName { get; set; }

        public string wRemark { get; set; }

        public string wStatusName { get; set; }

        public long wCrtBy { get; set; }

        public DateTime wCrtDt { get; set; }

        public DateTime wUpdDt { get; set; }

        public long wUpdBy { get; set; }

        public string wType { get; set; }

        public string wListType { get; set; }

        public char wIsValidDateLessThanSixMnth { get; set; }

        public long wRefRid { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wDebitAgentCodeIn { get; set; }

        public DateTime wDebitDt { get; set; }

        public DateTime wExpDt { get; set; }

        public string wAccount { get; set; }

        public string wCName { get; set; }

        public DateTime wUpdDtVM { get; set; }

        public DateTime wCrtDtVM { get; set; }

        public int? wPassengerSeqNo { get; set; }

        public string wBookingStatus { get; set; }

        public string wApplicationType { get; set; }

        public string wApplicationStatus { get; set; }

        public decimal? wAmount { get; set; }

        public string wApprovalAgentCodeIn { get; set; }
        public long wRouteRid { get; set; }
        public decimal wTicketPrice { get; set; }
        public DateTime wDepartDt { get; set; }
        public DateTime wArriveDt { get; set; }

        public string wOrderNo { get; set; }
        public char wIsReturn { get; set; }
        public long wDepartureAirport { get; set; }
        public string wClassCd { get; set; }
        public string wDepartureTerminal { get; set; }
        public char wIsWaiting { get; set; }
        public string wCurrCode { get; set; }
        public char wIsDomesticFlight { get; set; }
        public long wArrivalAirport { get; set; }
        public string wArrivalTerminal { get; set; }

        public ObservableCollection<Option> AirportLst { get; set; }

        private string __wRefNo { get; set; }

        public string wRefNo {
            get {
                return this.__wRefNo;
            }
            set {
                this.__wRefNo = value;
                this.NotifyPropertyChanged("wRefNo");
            }
        }

        private string __wStatus { get; set; }

        public string wStatus {
            get {
                return this.__wStatus;
            }
            set {
                this.__wStatus = value;
                this.NotifyPropertyChanged("wStatus");
            }
        }

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private SetPersonInfoResult pPersonInfoResultField;

        [System.Runtime.Serialization.DataMemberAttribute()]
        public SetPersonInfoResult pPersonInfoResult {
            get {
                return this.pPersonInfoResultField;
            }
            set {
                if ((object.ReferenceEquals(this.pPersonInfoResultField, value) != true)) {
                    this.pPersonInfoResultField = value;
                    this.NotifyPropertyChanged("pPersonInfoResult");
                }
            }
        }

        [System.Runtime.Serialization.OptionalFieldAttribute()]
        private SetPersonTravelDocInfoResult pPersonTravelDocInfoResultField;

        [System.Runtime.Serialization.DataMemberAttribute()]
        public SetPersonTravelDocInfoResult pPersonTravelDocInfoResult {
            get {
                return this.pPersonTravelDocInfoResultField;
            }
            set {
                if ((object.ReferenceEquals(this.pPersonTravelDocInfoResultField, value) != true)) {
                    this.pPersonTravelDocInfoResultField = value;
                    this.NotifyPropertyChanged("pPersonTravelDocInfoResult");
                }
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void NotifyPropertyChanged(string property) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(property));
            }
        }

        public bool CanShowComplete { get; set; }
        public bool CanShowCancel { get; set; }
        public bool CanShowRefund { get; set; }
        public bool CanShowUnqualified { get; set; }
        public bool CanShowChangeOrder { get; set; }
    }
}