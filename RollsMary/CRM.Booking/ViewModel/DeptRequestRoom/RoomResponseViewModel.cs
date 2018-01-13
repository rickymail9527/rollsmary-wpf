using CRM.Booking.Model;
using Microstar.Navigator.MvvmSharp;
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
