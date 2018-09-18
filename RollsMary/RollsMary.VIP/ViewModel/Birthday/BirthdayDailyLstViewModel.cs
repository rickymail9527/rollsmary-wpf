using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Model;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Media;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class BirthdayDailyLstViewModel : MvvmObserver {
        private IVIPRepository __repository;
        private ReadOnlyCollection<Option> __deptLst;
        private ReadOnlyCollection<Option> __giftTypeLst;
        private ReadOnlyCollection<Option> __giftStatusLst;
        private ReadOnlyCollection<Option> __agentIdentityLst;

        private string __calendarType;
        private string __region;
        private string __approvedStatus;
        private string __giftStatus;

        public string BirthdayStr {
            get {
                string _result = null;
                //if (__calendarType == "Lunar") {
                //    _result = ChineseCalendar.GetLunarYearMonthDay(this.Birthday);
                //} else {
                _result = this.Birthday.ToString("yyyy-MM-dd");
                //}

                return _result;
            }
        }

        private DateTime __birthday;
        public DateTime Birthday {
            get { return __birthday; }
            private set {
                this.SetValue(ref __birthday, value);
                this.NotifyPropertyChanged(nameof(this.BirthdayStr));
            }
        }

        private ObservableCollection<BirthdayDailyModel> __birthdayDailyLst;
        public ObservableCollection<BirthdayDailyModel> BirthdayDailyLst {
            get { return __birthdayDailyLst ?? (__birthdayDailyLst = new ObservableCollection<BirthdayDailyModel>()); }
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "VIPBIRTHDAY";

            base.Set_ViewModel();
        }

        public BirthdayDailyLstViewModel(DateTime birthday, string calendarType, string region, string approvedStatus, string giftStatus) {
            this.Birthday = birthday;

            this.__calendarType = calendarType;
            this.__region = region;
            this.__approvedStatus = approvedStatus;
            this.__giftStatus = giftStatus;


            this.__repository = new VIPRepository();
        }

        public void BirthdayDailyLstView_Loaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }

        private async void LoadData() {
            try {
                this.IsBusy = true;

                this.__deptLst = OptionLst.LoadBirthdayDept();
                this.__giftTypeLst = OptionLst.LoadGiftType(false);
                this.__giftStatusLst = OptionLst.LoadGiftStatus(false);
                this.__agentIdentityLst = this.LoadAgentIdentity();

                var _rp = await Task.Run(() => this.LoadBirthdayDailyLst());
                this.LoadBirthdayDailyLstCallback(_rp);

            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private ReadOnlyCollection<Option> LoadAgentIdentity() {
            var _lst = new ReadOnlyCollection<Option>(AgentIdentityDtlLst.Options);
            _lst.Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)));

            return _lst;
        }

        private GetBirthdayDailyLstRp LoadBirthdayDailyLst() {
            var _filterLst = new Dictionary<string, string> {
                    { "pBirthday", this.Birthday.ToString("yyyy-MM-dd") },
                    { "pCalendarType", this.__calendarType },
                    { "pRegion", this.__region },
                    { "pApprovedStatus", this.__approvedStatus },
                    { "pGiftStatus", this.__giftStatus },
                    { "pDeptFollow", string.Join(",", LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == this.FunctionCd && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")))}
                };

            var _rt = new GetBirthdayDailyLstRt {
                pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetBirthdayDailyLst(_rt);
        }

        private void LoadBirthdayDailyLstCallback(GetBirthdayDailyLstRp _rp) {
            if (_rp.msg == "OK") {
                var _lst = _rp.wLst?.Select(item => new BirthdayDailyModel {
                    GiftTypeName = this.__giftTypeLst.FirstOrDefault(x => x.Key == item.wGiftType)?.Title,
                    GiftTypeColor = this.__giftTypeLst.FirstOrDefault(x => x.Key == item.wGiftType)?.Color,
                    AgentCode_Display = item.wAgentCode_Display,
                    AgentName = item.wAgentName,
                    AgentIdentityName = this.__agentIdentityLst.FirstOrDefault(x => x.Key == item.wAgentIdentity)?.Title,
                    AgentIdentityColor = this.__agentIdentityLst.FirstOrDefault(x => x.Key == item.wAgentIdentity)?.Color,
                    PersonName = item.wPersonName,
                    GiftStatusName = this.__giftStatusLst.FirstOrDefault(x => x.Key == item.wGiftStatus)?.Title,
                    GiftStatusColor = this.__giftStatusLst.FirstOrDefault(x => x.Key == item.wGiftStatus)?.Color,
                    FollowDeptName = this.__deptLst.FirstOrDefault(x => x.KeyID == item.wFollowDeptRid)?.Title,
                    FollowDeptColor = this.__deptLst.FirstOrDefault(x => x.KeyID == item.wFollowDeptRid)?.Color ?? this.__deptLst.First().Color,
                    FollowTeamName = item.wFollowTeamName,
                    FollowUsrName = item.wFollowUsrName
                });

                this.BirthdayDailyLst.Clear();
                this.BirthdayDailyLst.AddRange(_lst);
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
        }
    }
}
