using CRM.Booking.Model;
using Microstar.Navigator.MvvmSharp;
using System;
using System.Collections.ObjectModel;

namespace CRM.Booking.ViewModel {
    public sealed class RoomResponseViewModel : MvvmObserver {
        public int RoomRequestRid { get; set; }

        private ObservableCollection<RollingModel> __rollingLst;
        public ObservableCollection<RollingModel> RollingLst {
            get { return __rollingLst ?? (__rollingLst = new ObservableCollection<RollingModel>()); }
            private set { this.SetValue(ref __rollingLst, value); }
        }

        private ObservableCollection<RoomResponseModel> __roomResponseLst;
        public ObservableCollection<RoomResponseModel> RoomResponseLst {
            get { return __roomResponseLst ?? (__roomResponseLst = new ObservableCollection<RoomResponseModel>()); }
            private set { this.SetValue(ref __roomResponseLst, value); }
        }

        public RoomResponseViewModel() {
            this.RollingLst.Add(new RollingModel("1000001080") { Date = DateTime.Parse("2018-01-01"), RollingPercent = 0.5, RollingSummary = 32621 });
            this.RollingLst.Add(new RollingModel("1000001080") { Date = DateTime.Parse("2017-12-01"), RollingPercent = 0.5, RollingSummary = 32621 });
            this.RollingLst.Add(new RollingModel("1000001080") { Date = DateTime.Parse("2017-11-01"), RollingPercent = 0.5, RollingSummary = 32621 });

            this.RoomResponseLst.Add(new RoomResponseModel(this.RoomRequestRid) { IsEdit = true });
        }

        #region Events
        public void CreateRoomResponse() {
            this.RoomResponseLst.Insert(0, new RoomResponseModel(this.RoomRequestRid) { IsEdit = true });
        }

        public void SaveRoomResponse(RoomResponseModel roomResponse) {
            if (roomResponse != null) {
                roomResponse.IsEdit = false;
            }
        }

        public void EditRoomResponse(RoomResponseModel roomResponse) {
            if (roomResponse != null) {
                if (roomResponse.IsEditabled) {
                    roomResponse.IsEdit = true;
                }
            }
        }

        public void DeleteRoomResponse(RoomResponseModel roomResponse) {
            this.RoomResponseLst.Remove(roomResponse);
        }
        #endregion
    }
}
