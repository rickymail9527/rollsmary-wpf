using CRM.Booking.Model;
using Microstar.Navigator.MvvmSharp;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class RoomRequestViewModel : MvvmObserver {
        private string __deptCd;

        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value)) {
                    this.RoomRequestLst.Foreach(item => item.IsExpanded = value);
                }
            }
        }

        private ObservableCollection<RoomRequestModel<RoomResponseViewModel>> __roomRequestLst;
        public ObservableCollection<RoomRequestModel<RoomResponseViewModel>> RoomRequestLst {
            get { return __roomRequestLst ?? (__roomRequestLst = new ObservableCollection<RoomRequestModel<RoomResponseViewModel>>()); }
            private set { this.SetValue(ref __roomRequestLst, value); }
        }

        public RoomRequestViewModel() {
            this.RoomRequestLst.Add(new RoomRequestModel<RoomResponseViewModel> { RowId = 1, IsExpanded = true, AgentCode_Display = "(AA) 001組1111", AgentCode_CName = "李四", RequestNo = "000000001", IsEdit = true });
            this.RoomRequestLst.Add(new RoomRequestModel<RoomResponseViewModel> { DeptCd = "CS", AgentCode_Display = "(AA) 001組2222", AgentCode_CName = "張三", RequestNo = "000000002" });
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {

        }

        public void SetDepartment(string deptCd) {
            this.__deptCd = deptCd;
        }

        #region Events
        public void ExpandedButton_Click(object sender, RoutedEventArgs e) {
            if (this.RoomRequestLst.All(item => item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestLst.All(item => !item.IsExpanded))
                this.IsExpandedAll = false;
        }

        public void ExpandedButton_Checked(RoomRequestModel<RoomResponseViewModel> roomRequest) {

        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {

        }

        public void CreateRoomRequest() {
            this.RoomRequestLst.Insert(0, new RoomRequestModel<RoomResponseViewModel> { IsEdit = true });
        }

        public void SaveRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                roomRequest.IsEdit = false;
            }
        }

        public void EditRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            if (roomRequest != null) {
                if (roomRequest.IsEditabled) {
                    roomRequest.IsEdit = true;
                }
            }
        }

        public void DeleteRoomRequest(RoomRequestModel<RoomResponseViewModel> roomRequest) {
            this.RoomRequestLst.Remove(roomRequest);
        }
        #endregion
    }
}
