using CRM.Booking.Helper;
using CRM.Booking.Model;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class RoomRequestSummaryViewModel : MvvmObserver {
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel();
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageNum):
                                break;
                            default:
                                break;
                        }
                    };

                }
                return __pageVM;
            }
        }

        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value)) {
                    // 有子項的才可以展開
                    this.RoomRequestSummaryLst.Foreach(item => item.IsExpanded = value);
                }
            }
        }

        private ObservableCollection<RoomRequestSummaryModel> __roomRequestSummaryLst;
        public ObservableCollection<RoomRequestSummaryModel> RoomRequestSummaryLst {
            get { return __roomRequestSummaryLst ?? (__roomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>()); }
            private set { this.SetValue(ref __roomRequestSummaryLst, value); }
        }

        public RoomRequestSummaryViewModel() {
            this.LoadData();
        }

        public void ExpandedButton_Checked(object sender, RoutedEventArgs e) {
            if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || !item.IsExpanded))
                this.IsExpandedAll = false;
        }

        private void LoadData() {
            List<RoomRequestSummaryModel> _roomAllotmentLst = null;

            BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _roomAllotmentLst = this.LoadData(this.PageVM.PageNum, this.PageVM.PageSize)
                ),
                () => this.LoadHotelRoomDataCallback(_roomAllotmentLst),
                e => { }
            );
        }

        private List<RoomRequestSummaryModel> LoadData(int pageNum, int pageSize) {
            List<RoomRequestSummaryModel> roomAllotmentLst = null;

            //if (pageNum > 0 && pageSize > 0) 
            {
                roomAllotmentLst = new List<RoomRequestSummaryModel>();

                var room = new RoomRequestSummaryModel { Title = "星際酒店" };
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel {
                    Title = "標準雙人房",
                    RoomRequestAmt = 1,
                    RoomAllotmentAmt = 1,
                    RoomCompletedAmt = 1
                });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "豪華雙人房" });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "行政套房" });

                roomAllotmentLst.Add(room);

                room = new RoomRequestSummaryModel { Title = "永利酒店" };
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel {
                    Title = "標準雙人房",
                    RoomRequestAmt = 4,
                    RoomAllotmentAmt = 2,
                    RoomCompletedAmt = 1
                });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "豪華雙人房" });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "行政套房" });

                roomAllotmentLst.Add(room);

                room = new RoomRequestSummaryModel { Title = "美高米酒店" };
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel {
                    Title = "標準雙人房",
                    RoomRequestAmt = 4,
                    RoomAllotmentAmt = 2,
                    RoomCompletedAmt = 1
                });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "豪華雙人房" });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "行政套房" });

                room = new RoomRequestSummaryModel { Title = "永利皇宮酒店" };
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel {
                    Title = "標準雙人房",
                    RoomRequestAmt = 4,
                    RoomAllotmentAmt = 2,
                    RoomCompletedAmt = 1
                });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "豪華雙人房" });
                room.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel { Title = "行政套房" });

                roomAllotmentLst.Add(room);
            }

            return roomAllotmentLst;
        }

        private void LoadHotelRoomDataCallback(IEnumerable<RoomRequestSummaryModel> roomAllotmentLst, bool sumHotelRoomLst = true) {
            this.RoomRequestSummaryLst.Clear();

            if (roomAllotmentLst?.Any() == true) {
                // 計算所有酒店房間配額等信息，不能刪掉
                if (sumHotelRoomLst)
                    this.RoomRequestSummaryLst.Add(new RoomRequestSummaryModel {
                        Title = Lang.txtAllHotelRoomTitle,
                        RoomAllotmentAmt = roomAllotmentLst.Sum(item => item.RoomAllotmentAmt),
                        RoomRequestAmt = roomAllotmentLst.Sum(item => item.RoomRequestAmt),
                        RoomCompletedAmt = roomAllotmentLst.Sum(item => item.RoomCompletedAmt)
                    });

                this.RoomRequestSummaryLst.AddRange(roomAllotmentLst);
            }
        }
    }
}
