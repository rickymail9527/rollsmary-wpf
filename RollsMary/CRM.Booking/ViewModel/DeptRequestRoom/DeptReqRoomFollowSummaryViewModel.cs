using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class DeptReqRoomFollowSummaryViewModel : DeptRoomBase {
        #region PROPERTY
        private bool __isFollowQueryVisible;
        public bool IsFollowQueryVisible {
            get { return __isFollowQueryVisible; }
            set { this.SetValue(ref __isFollowQueryVisible, value); }
        }

        private ObservableCollection<GetDeptReqRoomFollowSummaryResult> __followSummaryLst;
        public ObservableCollection<GetDeptReqRoomFollowSummaryResult> FollowSummaryLst {
            get { return __followSummaryLst; }
            set { this.SetValue(ref __followSummaryLst, value); }
        }

        private ObservableCollection<FollowQueryModel> __followStaffLst;
        private ObservableCollection<FollowQueryModel> __followQueryLst;
        public ObservableCollection<FollowQueryModel> FollowQueryLst {
            get { return __followQueryLst ?? (__followQueryLst = new ObservableCollection<FollowQueryModel>()); }
            set { this.SetValue(ref __followQueryLst, value); }
        }

        private string __followStaffFilterText = string.Empty;
        public string FollowStaffFilterText {
            get { return __followStaffFilterText; }
            set {
                if (this.SetValue(ref __followStaffFilterText, value?.ToUpper().Trim())) {
                    var _lst = this.__followStaffLst?.Where(item => string.IsNullOrWhiteSpace(__followStaffFilterText) || item.StaffName.ToUpper().Contains(__followStaffFilterText)).ToArray();

                    this.FollowQueryLst = new ObservableCollection<FollowQueryModel>(_lst);
                }
            }
        }
        #endregion

        #region ICOMMAND
        public override ICommand SaveCommand => this.Binding_RelayCommand(CommandLst.Ext1Command);
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = wFunctionCd;
            this.Ext1ActionType = "FOLLOWSUMMARY";

            base.Set_ViewModel();
        }

        public override void Run_Ext1Command() {
            this.SaveFollowQuery();
        }
        #endregion

        #region LOAD DATA
        public async void OnLoaded(object sender, RoutedEventArgs e) {
            this.IsBusy = true;

            await this.LoadDeptReqRoomFollowStaff();
            await this.LoadDeptRoomFollowQuery();
            await this.LoadDeptReqRoomFollowSummary();

            this.FollowQueryLst.AddRange(__followStaffLst);

            this.IsBusy = false;
        }

        private async Task LoadDeptReqRoomFollowStaff() {
            try {
                var _lst = await Task.Run(() => DeptRoomOptions.GetStaffLst("ROOM"));

                this.__followStaffLst = new ObservableCollection<FollowQueryModel>();
                this.__followStaffLst.AddRange(_lst.Where(item => item.IsEnabled).Select(item => new FollowQueryModel { StaffRID = item.KeyID.Value, StaffName = item.Title.Split('-')[0] }));
            } catch { }
        }

        private async Task LoadDeptRoomFollowQuery() {
            var _rp = default(GetDeptRoomFollowQueryRp);
            try {
                var _rt = new GetDeptRoomFollowQueryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pLangCd = LoginInfo.wUsrSysLang
                };

                _rp = await Task.Run(() => Repository.GetDeptRoomFollowQuery(_rt));
            } catch (Exception e) {
                _rp = new GetDeptRoomFollowQueryRp { msg = e.Message };
            } finally {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        foreach (var item in _rp.wLst) {
                            this.__followStaffLst?.Where(x => x.StaffRID == item.RowID).Foreach(x => x.IsSelected = true);
                        }
                    }
                }
            }
        }

        private async Task LoadDeptReqRoomFollowSummary() {
            var _rp = default(GetDeptReqRoomFollowSummaryRp);

            try {
                var _rt = new GetDeptReqRoomFollowSummaryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pDeptCd = this.DeptCd,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => Repository.GetDeptReqRoomFollowSummary(_rt));
            } catch (Exception e) {
                _rp = new GetDeptReqRoomFollowSummaryRp { msg = e.Message };
            } finally {
                this.FollowSummaryLst?.Clear();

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
                    if (_rp != null) {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                }
            }
        }

        private SetDeptRoomFollowQueryRp SetDeptRoomFollowQuery(long[] pFollowUser) {
            try {
                var _rt = new SetDeptRoomFollowQueryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                    pFollowUser = pFollowUser
                };
                return Repository.SetDeptRoomFollowQuery(_rt);
            } catch (Exception e) {
                return new SetDeptRoomFollowQueryRp { msg = e.Message };
            }
        }
        #endregion

        private async void SaveFollowQuery() {
            var _rp = default(SetDeptRoomFollowQueryRp);

            try {
                this.IsBusy = true;

                var _rt = new SetDeptRoomFollowQueryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                    pFollowUser = this.__followStaffLst?.Where(item => item.IsSelected).Select(item => item.StaffRID).ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                };

                _rp = await Task.Run(() => Repository.SetDeptRoomFollowQuery(_rt));
            } catch (Exception e) {
                _rp = new SetDeptRoomFollowQueryRp { msg = e.Message };
            } finally {
                if (_rp?.msg == "OK") {
                    await this.LoadDeptReqRoomFollowSummary();

                    this.IsFollowQueryVisible = false;
                }

                this.IsBusy = false;
            }
        }
    }
}