using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Media;

namespace RollsMary.VIP.ViewModel.Birthday {
    public sealed class BirthdayLstViewModel : MvvmObserver {
        private bool __isInitial = true;
        private BackgroundWorker __bgWorker;
        private IVIPRepository __repositoty;

        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 15 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageNum):
                                this.LoadData();
                                break;
                            default:
                                break;
                        }
                    };

                }
                return __pageVM;
            }
        }

        private DateTime __birthday;
        public DateTime Birthday {
            get { return __birthday; }
            set { this.SetValue(ref __birthday, value); }
        }

        private ObservableCollection<Option> __giftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return __giftTypeLst ?? (__giftTypeLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __approvedStatusLst;
        public ObservableCollection<Option> ApprovedStatusLst {
            get { return __approvedStatusLst ?? (__approvedStatusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __giftStatusLst;
        public ObservableCollection<Option> GiftStatusLst {
            get { return __giftStatusLst ?? (__giftStatusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<Option> __agentIdentityLst;
        public ObservableCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst ?? (__agentIdentityLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<BirthdayDtlViewModel> __birthdayLst;
        public ObservableCollection<BirthdayDtlViewModel> BirthdayLst {
            get { return __birthdayLst ?? (__birthdayLst = new ObservableCollection<BirthdayDtlViewModel>()); }
        }

        public BirthdayLstViewModel() {
            __repositoty = new VIPRepository();
        }

        public void SetBirthday(DateTime pBirthday) {
            this.Birthday = pBirthday;

            this.LoadData();
        }

        #region Load Data
        public void LoadData() {
            string[] filter = null;
            //var reqNoFilter = this.FilterLst.First(item => item.Name == "RequestNo");
            //if (!string.IsNullOrWhiteSpace(reqNoFilter.Text)) {
            //    filter = new[] { reqNoFilter.ToString() };
            //} else {
            //    filter = this.FilterLst.Select(item => item.ToString()).ToArray();
            //}

            this.LoadData(filter);
        }

        private async void LoadData(string[] filters) {
            try {
                this.IsBusy = true;

                GetBirthdayLstRp _rp = null;
                IEnumerable<Option> _giftTypeLst = null;
                IEnumerable<Option> _approvedStatusLst = null;
                IEnumerable<Option> _giftStatusLst = null;
                IEnumerable<Option> _agentIdentityLst = null;

                await Task.Run(() => Parallel.Invoke(
                    () => _giftTypeLst = this.__isInitial ? this.LoadGiftType() : null,
                    () => _approvedStatusLst = this.__isInitial ? this.LoadApprovedStatus() : null,
                    () => _giftStatusLst = this.__isInitial ? this.LoadGiftStatus() : null,
                    () => _agentIdentityLst = this.__isInitial ? this.LoadAgentIdentity() : null,
                    () => _rp = this.LoadVIPPersonBirthday(this.PageVM.PageNum, this.PageVM.PageSize, filters))
                );

                this.LoadGiftTypeCallback(_giftTypeLst, this.__isInitial);
                this.LoadApprovedStatusCallback(_approvedStatusLst, this.__isInitial);
                this.LoadGiftStatusCallback(_giftStatusLst, this.__isInitial);
                this.LoadAgentIdentityCallback(_agentIdentityLst, this.__isInitial);
                this.LoadVIPPersonBirthdayCallback(_rp);
                this.SetPage(_rp);

                this.__isInitial = false;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private IEnumerable<Option> LoadGiftType() {
            return Utils.GetCRMLookup("BIRTHDAY_GIFT_TYPE", false, false);
        }

        private void LoadGiftTypeCallback(IEnumerable<Option> giftTypeLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.GiftTypeLst.Clear();
                this.GiftTypeLst.AddRange(giftTypeLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush(Color.FromArgb(0xFF, 0x00, 0x00, 0x00)) }));
            }
        }

        private IEnumerable<Option> LoadApprovedStatus() {
            return new[] {
                new Option { Key = "N", Title = "未批核", wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = "已批核", wDescr = "#FF347BCC" }
            };
        }

        private void LoadApprovedStatusCallback(IEnumerable<Option> approvedStatusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.ApprovedStatusLst.Clear();
                this.ApprovedStatusLst.AddRange(approvedStatusLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private IEnumerable<Option> LoadGiftStatus() {
            return new[] {
                new Option { Key = "N", Title = "未送出", wDescr = "#FFD0021B" },
                new Option { Key = "Y", Title = "已送出", wDescr = "#FF347BCC" }
            };
        }

        private void LoadGiftStatusCallback(IEnumerable<Option> giftStatusLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.GiftStatusLst.Clear();
                this.GiftStatusLst.AddRange(giftStatusLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private IEnumerable<Option> LoadAgentIdentity() {
            return AgentIdentityDtlLst.Options;
        }

        private void LoadAgentIdentityCallback(IEnumerable<Option> agentIdentityLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.AgentIdentityLst.Clear();
                this.AgentIdentityLst.AddRange(agentIdentityLst?.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) }));
            }
        }

        private GetBirthdayLstRp LoadVIPPersonBirthday(int pPageNum, int pPageSize, string[] filters) {
            try {
                string pFilterXML = $"<Filter pBirthday=\"{this.Birthday.ToString("yyyy-MM-dd")}\" {(filters?.Length > 0 ? string.Join(" ", filters.Where(filter => !string.IsNullOrWhiteSpace(filter))) : null)} />";
                var _rt = new GetBirthdayLstRt {
                    pFilterXML = pFilterXML,
                    bPageNum = pPageNum > 0 ? pPageNum : 1,
                    bPageSize = pPageSize > 0 ? pPageSize : 15,
                    bIp = LoginInfo.wCurrentIp
                };

                return __repositoty.GetBirthdayLst(_rt);
            } catch (Exception e) {
                return new GetBirthdayLstRp { msg = e.Message };
            }
        }

        private void LoadVIPPersonBirthdayCallback(GetBirthdayLstRp rp) {
            if (rp != null) {
                if (rp.msg == "OK") {
                    this.BirthdayLst.Clear();

                    if (rp.wLst?.Length > 0) {
                        var list = rp.wLst.Select(result => this.ConvertToBirthdayModel(result));
                        this.BirthdayLst.AddRange(list);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", rp.msg));
                }
            }
        }

        private BirthdayDtlViewModel ConvertToBirthdayModel(GetBirthdayLstResult pResult) {
            return new BirthdayDtlViewModel(pResult.RowID) {
                FollowDeptRid = pResult.wFollowDeptRid,
                GiftTypeCd = pResult.wGiftTypeCd,
                AgentCodeIn = pResult.wAgentCodeIn,
                AgentCode_Display = pResult.wAgentCode_Display,
                AgentName = pResult.wAgentName,
                AgentIdentity = pResult.wAgentIdentity,
                PersonName = pResult.wPersonName,
                ApprovedStatus = pResult.wApprovedStatus,
                GiftStatus = pResult.wGiftStatus,
                Birthday = pResult.wBirthday,
                PresetGiftDt = pResult.wPresetGiftDt
            };
        }

        private void SetPage(GetBirthdayLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
        #endregion
    }
}
