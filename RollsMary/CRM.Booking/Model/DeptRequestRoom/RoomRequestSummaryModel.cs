using Microstar.Navigator.MvvmSharp;
using System.Collections;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace CRM.Booking.Model {
    public class RoomRequestSummaryModel : MvvmObserver {
        private ObservableCollection<RoomRequestSummaryModel> __roomRequestSummaryLst;
        public ObservableCollection<RoomRequestSummaryModel> RoomRequestSummaryLst {
            get {
                if (__roomRequestSummaryLst == null) {
                    __roomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>();
                    __roomRequestSummaryLst.CollectionChanged += (sender, e) => this.HotelRoomLst_CollectionChanged(e.OldItems, e.NewItems);
                }
                return __roomRequestSummaryLst;
            }
            set {
                if (this.SetValue(ref __roomRequestSummaryLst, value)) {
                    if (value != null) {
                        value.CollectionChanged += (sender, e) => this.HotelRoomLst_CollectionChanged(e.OldItems, e.NewItems);
                    }
                }
            }
        }

        private void HotelRoomLst_CollectionChanged(IList oldItems, IList newItems) {
            if (oldItems?.Count > 0) {
                foreach (var item in oldItems) {
                    var room = item as RoomRequestSummaryModel;
                    if (room != null) {
                        room.PropertyChanged -= HotelRoomAllotment_PropertyChanged;
                    }
                }
            }

            if (newItems?.Count > 0) {
                foreach (var item in newItems) {
                    var room = item as RoomRequestSummaryModel;
                    if (room != null) {
                        room.PropertyChanged -= HotelRoomAllotment_PropertyChanged;
                        room.PropertyChanged += HotelRoomAllotment_PropertyChanged;
                    }
                }
            }
        }

        private void HotelRoomAllotment_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(this.RoomAllotmentAmt):
                case nameof(this.RoomRequestAmt):
                case nameof(this.RoomCompletedAmt):
                    this.NotifyPropertyChanged(e.PropertyName);
                    this.NotifyPropertyChanged(nameof(RoomRemainAmt));
                    this.NotifyPropertyChanged(nameof(RoomUnCompletedAmt));
                    break;
                default:
                    break;
            }
        }

        private bool __isExpanded;
        public bool IsExpanded {
            get { return __isExpanded; }
            set { this.SetValue(ref __isExpanded, value); }
        }

        public long? HotelRid { get; set; }
        public string HotelName { get; set; }
        public long? RoomRid { get; set; }
        public string RoomName { get; set; }

        private bool __isSelected;
        public bool IsSelected {
            get { return __isSelected; }
            set { this.SetValue(ref __isSelected, value); }
        }

        private string __title;
        public string Title {
            get { return __title; }
            set { this.SetValue(ref __title, value); }
        }

        private int __roomAllotmentAmt;
        public int RoomAllotmentAmt {
            get { return this.RoomRequestSummaryLst.Count > 0 ? this.RoomRequestSummaryLst.Sum(item => item.RoomAllotmentAmt) : __roomAllotmentAmt; }
            set {
                if (this.SetValue(ref __roomAllotmentAmt, value))
                    this.NotifyPropertyChanged(nameof(RoomRemainAmt));
            }
        }

        private int __roomRequestAmt;
        public int RoomRequestAmt {
            get { return this.RoomRequestSummaryLst.Count > 0 ? this.RoomRequestSummaryLst.Sum(item => item.RoomRequestAmt) : __roomRequestAmt; }
            set {
                if (this.SetValue(ref __roomRequestAmt, value))
                    this.NotifyPropertyChanged(nameof(RoomUnCompletedAmt));
            }
        }

        private int __roomCompletedAmt;
        public int RoomCompletedAmt {
            get { return this.RoomRequestSummaryLst.Count > 0 ? this.RoomRequestSummaryLst.Sum(item => item.RoomCompletedAmt) : __roomCompletedAmt; }
            set {
                if (this.SetValue(ref __roomCompletedAmt, value)) {
                    this.NotifyPropertyChanged(nameof(RoomRemainAmt));
                    this.NotifyPropertyChanged(nameof(RoomUnCompletedAmt));
                }
            }
        }

        public int RoomRemainAmt => this.RoomAllotmentAmt - this.RoomCompletedAmt;

        public int RoomUnCompletedAmt => this.RoomRequestAmt - this.RoomCompletedAmt;
    }
}
