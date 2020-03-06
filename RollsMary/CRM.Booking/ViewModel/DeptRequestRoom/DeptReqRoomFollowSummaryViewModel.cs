using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class DeptReqRoomFollowSummaryViewModel : DeptRoomBase {
        private string __deptCd;

        private readonly IBookingRepository __repositoty = new BookingRepository();

        public override void Set_ViewModel() {

            FunctionCd = "DEPTREQUESTROOM_FOLLOWSUMMARY";
            base.Set_ViewModel();
        }

        private ObservableCollection<GetDeptReqRoomFollowSummaryResult> __followSummaryLst;
        public ObservableCollection<GetDeptReqRoomFollowSummaryResult> FollowSummaryLst {
            get { return __followSummaryLst ?? (__followSummaryLst = new ObservableCollection<GetDeptReqRoomFollowSummaryResult>()); }
            set { this.SetValue(ref __followSummaryLst, value); }

        }

        private ObservableCollection<Option> __unTickedDeptRoomFollowLst;
        public ObservableCollection<Option> UntickedDeptRoomFollowLst {
            get { return __unTickedDeptRoomFollowLst ?? (__unTickedDeptRoomFollowLst = new ObservableCollection<Option>()); }
            set { this.SetValue(ref __unTickedDeptRoomFollowLst, value); }
        }

        private ObservableCollection<Option> __tickedDeptRoomFollowLst;
        public ObservableCollection<Option> TickedDeptRoomFollowLst {
            get { return __tickedDeptRoomFollowLst ?? (__tickedDeptRoomFollowLst = new ObservableCollection<Option>()); }
            set { this.SetValue(ref __tickedDeptRoomFollowLst, value); }
        }

        private Visibility __isVisFollowQuery = Visibility.Collapsed;
        public Visibility IsVisFollowQuery {
            get { return __isVisFollowQuery; }
            set { this.SetValue(ref __isVisFollowQuery, value); }
        }

        public DeptReqRoomFollowSummaryViewModel(string pDeptCd) {
            __deptCd = pDeptCd;
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }

        private async void LoadData() {
            this.IsBusy = true;

            var _rp = await Task.Run(() => this.LoadDeptReqRoomFollowSummary(this.__deptCd));

            this.LoadDeptReqRoomFollowSummaryCallback(_rp);

            this.IsBusy = false;
        }

        private GetDeptReqRoomFollowSummaryRp LoadDeptReqRoomFollowSummary(string pDeptCd) {
            try {
                var _rt = new GetDeptReqRoomFollowSummaryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pDeptCd = pDeptCd,
                    pLangCd = LoginInfo.wUsrSysLang
                };

                return this.__repositoty.GetDeptReqRoomFollowSummary(_rt);
            } catch (Exception e) {
                return new GetDeptReqRoomFollowSummaryRp { msg = e.Message };
            }
        }

        private GetDeptRoomFollowQueryRp LoadDeptRoomFollowQuery() {
            try {
                var _rt = new GetDeptRoomFollowQueryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pLangCd = LoginInfo.wUsrSysLang
                };
                return this.__repositoty.GetDeptRoomFollowQuery(_rt);

            } catch (Exception e) {
                return new GetDeptRoomFollowQueryRp { msg = e.Message };
            }
        }

        private void LoadDeptReqRoomFollowSummaryCallback(GetDeptReqRoomFollowSummaryRp _rp) {
            this.FollowSummaryLst.Clear();

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    var _lst = _rp.wLst.OrderBy(item => item.UnCompletedQty == 0)
                                       .ThenBy(item => item.UnCompletedQty)
                                       .ThenBy(item => item.CompletedQty).ToList();

                    this.FollowSummaryLst = new ObservableCollection<GetDeptReqRoomFollowSummaryResult>(_lst);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        public void SetDeptRoomFollow() {
            Check_ActionCodeProcess("UPDATE", new ModelBase() { }, "DEPTREQUESTROOM_FOLLOWSUMMARY");
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "DEPTREQUESTROOM_FOLLOWSUMMARY") {
                OnSetDeptRoomFollow();
            }
        }

        private SetDeptRoomFollowQueryRp SetDeptRoomFollowQuery(long[] pFollowUser) {
            try {
                var _rt = new SetDeptRoomFollowQueryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                    pFollowUser = pFollowUser
                };
                return this.__repositoty.SetDeptRoomFollowQuery(_rt);
            } catch (Exception e) {
                return new SetDeptRoomFollowQueryRp { msg = e.Message };
            }
        }

        public async void OnSetDeptRoomFollow() {
            var _pFollowLst = UntickedDeptRoomFollowLst.Where(item => item.IsSelected == true).Union(TickedDeptRoomFollowLst.Where(item => item.IsSelected == true)).Select(item => item.KeyID.Value).ToArray();

            var _rp = await Task.Run(() => this.SetDeptRoomFollowQuery(_pFollowLst));
            if (_rp?.msg == "OK") {
                this.LoadData();

                IsVisFollowQuery = Visibility.Collapsed;
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

        }



        public void Search(string pFollowQuery) {
            IsVisFollowQuery = Visibility.Visible;
            this.IsBusy = true;
            var _rp = this.LoadDeptRoomFollowQuery();
            var _allFollowLst = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(this.__deptCd, "ACTIVE", LoginInfo.wUsrSysLang);
            var _untickedFollowLst = _allFollowLst.Select(item => new Option { Title = LoginInfo.wUsrSysLang == "zh-TW" ? item.ChName : item.Ename, Key = item.RowID.ToString(), KeyID = item.RowID });

            if (_rp.msg == "OK") {
                if (_rp.wLst.Length > 0 && (_allFollowLst.Count > _rp.wLst.Length)) {
                    var _tickedFollowLst = _rp.wLst?.Where(item => item.wCName.Contains(pFollowQuery) || string.IsNullOrWhiteSpace(pFollowQuery))
                                                    .Select(item => new Option { Title = LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName, Key = item.RowID.ToString(), KeyID = item.RowID, IsSelected = true });


                    _untickedFollowLst = _untickedFollowLst.Where(unticked => !_tickedFollowLst.Any(ticked => ticked.KeyID == unticked.KeyID))
                                                           .Where(item => item.Title.Contains(pFollowQuery) || string.IsNullOrWhiteSpace(pFollowQuery))
                                                           .Select(item => new Option { Title = item.Title, Key = item.Key, KeyID = item.KeyID, IsSelected = false });
                    this.TickedDeptRoomFollowLst = new ObservableCollection<Option>(_tickedFollowLst);
                } else {
                    _untickedFollowLst = _untickedFollowLst.Where(item => item.Title.Contains(pFollowQuery) || string.IsNullOrWhiteSpace(pFollowQuery)).Select(item => new Option { Title = item.Title, Key = item.Key, KeyID = item.KeyID, IsSelected = false });
                }
                this.UntickedDeptRoomFollowLst = new ObservableCollection<Option>(_untickedFollowLst);


            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
            this.IsBusy = false;

        }
    }
}

