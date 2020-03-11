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
                case nameof(this.AllotmentQty):
                case nameof(this.RequestQty):
                case nameof(this.CompletedQty):
                    this.NotifyPropertyChanged(e.PropertyName);
                    this.NotifyPropertyChanged(nameof(BalanceQty));
                    this.NotifyPropertyChanged(nameof(UnCompletedQty));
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

        private int __allotmentQty;
        public int AllotmentQty {
            get { return this.RoomRequestSummaryLst.Count > 0 ? this.RoomRequestSummaryLst.Sum(item => item.AllotmentQty) : __allotmentQty; }
            set {
                if (this.SetValue(ref __allotmentQty, value))
                    this.NotifyPropertyChanged(nameof(BalanceQty));
            }
        }

        private int __requestQty;
        public int RequestQty {
            get { return __requestQty; }
            set {
                if (this.SetValue(ref __requestQty, value))
                    this.NotifyPropertyChanged(nameof(UnCompletedQty));
            }
        }

        private int __completedQty;
        public int CompletedQty {
            get { return __completedQty; }
            set {
                if (this.SetValue(ref __completedQty, value)) {
                    this.NotifyPropertyChanged(nameof(BalanceQty));
                    this.NotifyPropertyChanged(nameof(UnCompletedQty));
                }
            }
        }

        public int __queueQty;
        public int QueueQty {
            get { return __queueQty; }
            set { this.SetValue(ref __queueQty, value); }
        }

        public int BalanceQty => this.AllotmentQty - this.CompletedQty;

        public int UnCompletedQty => this.RequestQty - this.CompletedQty;
    }
}
