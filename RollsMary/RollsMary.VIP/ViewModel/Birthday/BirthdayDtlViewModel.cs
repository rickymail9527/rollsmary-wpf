using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel.DataAnnotations;
using System.IO;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.VIP.ViewModel.Birthday {
    public sealed class BirthdayDtlViewModel : MvvmObserver {
        private DateTime __birthdayOfThisYear;
        private IVIPRepository __repository;

        /// <summary>
        /// 
        /// </summary>
        /// <param name="pRowID"></param>
        /// <param name="pVIPPersonRid"></param>
        /// <param name="pYear"></param>
        /// <param name="pIsLeapMonth"></param>
        /// <param name="pBirthdayOfThisYear">// 今年生日（日曆選擇新曆日曆），用來計算預算</param>
        public BirthdayDtlViewModel(long pRowID, long pVIPPersonRid, int pYear, char pIsLeapMonth, DateTime pBirthdayOfThisYear) {
            this.RowID = pRowID;
            this.VIPPersonRid = pVIPPersonRid;
            this.Year = pYear;
            this.IsLeapMonth = pIsLeapMonth;

            this.__birthdayOfThisYear = pBirthdayOfThisYear;
            this.__repository = new VIPRepository();
        }

        public long RowID { get; }

        public long VIPPersonRid { get; }

        public int Year { get; }

        public char IsLeapMonth { get; }

        private bool __isEditabled = true;
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        // 是否顯示生日禮物
        private bool __isGiftDetailVisible;
        public bool IsGiftDetailVisible {
            get { return __isGiftDetailVisible; }
            set { this.SetValue(ref __isGiftDetailVisible, value); }
        }

        // 跟進部門
        private long __followDeptRid;
        public long FollowDeptRid {
            get { return __followDeptRid; }
            set { this.SetValue(ref __followDeptRid, value); }
        }

        // 部門綁定到客戶頭像顏色，不要刪除此屬性
        private Option __followDept;
        public Option FollowDept {
            get { return __followDept; }
            set { this.SetValue(ref __followDept, value); }
        }

        // 禮物類別
        private string __giftType;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtBirthdayGiftType))]
        public string GiftType {
            get { return __giftType; }
            set {
                var _oldValue = __giftType;
                var _newValue = value;
                if (this.SetValue(ref __giftType, value))
                    this.UpdateBirthdayGiftDate(_oldValue, _newValue);
            }
        }

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { this.SetValue(ref __agentCodeIn, value); }
        }

        private string __agentCode_display;
        public string AgentCode_Display {
            get { return __agentCode_display; }
            set { this.SetValue(ref __agentCode_display, value); }
        }

        private string __agentName;
        public string AgentName {
            get { return __agentName; }
            set { this.SetValue(ref __agentName, value); }
        }

        private string __agentIdentity;
        public string AgentIdentity {
            get { return __agentIdentity; }
            set { this.SetValue(ref __agentIdentity, value); }
        }

        private string __personName;
        public string PersonName {
            get { return __personName; }
            set { this.SetValue(ref __personName, value); }
        }

        private string __relationship;
        public string Relationship {
            get { return __relationship; }
            set { this.SetValue(ref __relationship, value); }
        }

        // 慶生日期為新曆/農曆
        private bool __isChineseCalendar;
        public bool IsChineseCalendar {
            get { return __isChineseCalendar; }
            set { this.SetValue(ref __isChineseCalendar, value); }
        }

        // 慶生日期（VIP客戶資料設定）
        private DateTime? __birthday;
        public DateTime? Birthday {
            get { return __birthday; }
            set { this.SetValue(ref __birthday, value); }
        }

        // 送禮日期
        private DateTime? __presetGiftDt;
        public DateTime? PresetGiftDt {
            get { return __presetGiftDt; }
            set { this.SetValue(ref __presetGiftDt, value); }
        }

        // 預算比例
        private decimal __budgetRatio;
        public decimal BudgetRatio {
            get { return __budgetRatio; }
            set { this.SetValue(ref __budgetRatio, value); }
        }

        // 三月平均轉碼數
        private decimal __rollingAvgAmt;
        public decimal RollingAvgAmt {
            get { return __rollingAvgAmt; }
            set { this.SetValue(ref __rollingAvgAmt, value); }
        }

        // 欠M數
        private decimal __creditAmt;
        public decimal CreditAmt {
            get { return __creditAmt; }
            set { this.SetValue(ref __creditAmt, value); }
        }

        private string __approvedStatus;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtApprovedStatus))]
        public string ApprovedStatus {
            get { return __approvedStatus; }
            set {
                this.SetValue(ref __approvedStatus, value);
                // 未後批核的生日不允許發送禮物
                if (value != "Y")
                    this.GiftStatus = "N";
            }
        }

        private string __giftStatus;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtBirthdayGiftStatus))]
        public string GiftStatus {
            get { return __giftStatus; }
            set {
                if (this.SetValue(ref __giftStatus, value)) {
                    if (value == "Y")
                        this.PresetGiftDt = DateTime.Today;
                }
            }
        }

        private string __smsStatus;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtBirthdaySMSStatus))]
        public string SMSStatus {
            get { return __smsStatus; }
            set { this.SetValue(ref __smsStatus, value); }
        }

        private bool __isPushWeChat;
        public bool IsPushWeChat {
            get { return __isPushWeChat; }
            set { this.SetValue(ref __isPushWeChat, value); }
        }

        private string __region;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtRegionTitle))]
        public string Region {
            get { return __region; }
            set { this.SetValue(ref __region, value); }
        }

        private string __isRefusedContact;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtRefusedContact))]
        public string IsRefusedContact {
            get { return __isRefusedContact; }
            set { this.SetValue(ref __isRefusedContact, value); }
        }

        [Required(ErrorMessage = nameof(Lang.txtAgentFollowTeam))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtAgentFollowTeam))]
        public long? FollowTeamRid => FollowTeam?.KeyID;

        // 排序
        public string FollowTeamName => FollowTeam?.Title;

        private Option __followTeam;
        [Required(ErrorMessage = nameof(Lang.txtAgentFollowTeam))]
        public Option FollowTeam {
            get { return __followTeam; }
            set {
                this.SetValue(ref __followTeam, value);

                // 更新跟進部門
                this.FollowDeptRid = this.AgentFollowLst?.FirstOrDefault(item => item.wTeamRid == value?.KeyID)?.wDeptRid ?? 0;

                // 更新跟進人
                var _lst = this.AgentFollowLst?.Where(item => item.wTeamRid == value?.KeyID).Select(item => new Option { KeyID = item.wUsrRid, Title = item.wUsrName }).ToList();
                this.FollowUsrLst = _lst?.Count > 0 ? new ReadOnlyCollection<Option>(_lst) : null;
            }
        }

        [Required(ErrorMessage = nameof(Lang.txtAgentFollowUsr))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtAgentFollowUsr))]
        public long? FollowUsrRid => FollowUsr?.KeyID;

        // 排序
        public string FollowUsrName => FollowUsr?.Title;

        private Option __followUsr;
        [Required(ErrorMessage = nameof(Lang.txtAgentFollowUsr))]
        public Option FollowUsr {
            get { return __followUsr; }
            set { this.SetValue(ref __followUsr, value); }
        }

        private string __updBy;
        public string UpdBy {
            get { return __updBy; }
            set { this.SetValue(ref __updBy, value); }
        }

        private DateTime __updDt;
        public DateTime UpdDt {
            get { return __updDt; }
            set { this.SetValue(ref __updDt, value); }
        }

        private ReadOnlyCollection<Option> __followTeamLst;
        public ReadOnlyCollection<Option> FollowTeamLst {
            get { return __followTeamLst; }
            set { this.SetValue(ref __followTeamLst, value); }
        }

        private ReadOnlyCollection<Option> __followUsrLst;
        public ReadOnlyCollection<Option> FollowUsrLst {
            get { return __followUsrLst; }
            set { this.SetValue(ref __followUsrLst, value); }
        }

        // 戶口下的所有跟進組別、跟進人
        private ReadOnlyCollection<GetAgentFollowForVIPResult> __agentFollowLst;
        public ReadOnlyCollection<GetAgentFollowForVIPResult> AgentFollowLst {
            get { return __agentFollowLst; }
            set {
                this.SetValue(ref __agentFollowLst, value);

                var _lst = value?.GroupBy(item => new { item.wTeamRid, item.wTeamName }).Select(item => new Option { KeyID = item.Key.wTeamRid, Title = item.Key.wTeamName }).ToList();
                this.FollowTeamLst = _lst?.Count > 0 ? new ReadOnlyCollection<Option>(_lst) : null;
            }
        }

        private ObservableCollection<BirthdayGiftDtlViewModel> __birthdayGiftLst;
        public ObservableCollection<BirthdayGiftDtlViewModel> BirthdayGiftLst {
            get { return __birthdayGiftLst ?? (__birthdayGiftLst = new ObservableCollection<BirthdayGiftDtlViewModel>()); }
        }

        public void OnLoaded() {
            this.LoadData(this.RowID, this.__birthdayOfThisYear);
        }

        #region LoadData
        private async void LoadData(long pBirthdayRid, DateTime pBirthday) {
            try {
                var _rp = await Task.Run(() => this.LoadBirthdayGift(pBirthdayRid, pBirthday));

                this.LoadBirthdayGiftCallback(_rp);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }
        }

        private GetBirthdayGiftLstRp LoadBirthdayGift(long pBirthdayRid, DateTime pBirthday) {
            var _rt = new GetBirthdayGiftLstRt {
                pBirthdayRid = pBirthdayRid,
                pBirthday = pBirthday,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pBirthdayRid > 0 ? __repository?.GetBirthdayGiftLst(_rt) : null;
        }

        private void LoadBirthdayGiftCallback(GetBirthdayGiftLstRp _rp) {
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    this.BirthdayGiftLst.Clear();

                    if (_rp.wLst?.Length > 0) {
                        var _lst = _rp.wLst.Select(result => this.ConvertToBirthdayGiftModel(result));
                        this.BirthdayGiftLst.AddRange(_lst);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private BirthdayGiftDtlViewModel ConvertToBirthdayGiftModel(GetBirthdayGiftLstResult result) {
            return new BirthdayGiftDtlViewModel(result.RowID, result.RowID, result.wDocumentRid, result.wActionType) {
                GiftReason = result.wGiftReason,
                Gender = result.wGender,
                BudgetCurrency = result.wBudgetCurrency,
                BudgetAmt = result.wBudgetAmt,
                CostCurrency = result.wCostCurrency,
                CostAmt = result.wCostAmt,
                ImageData = result.wDocumentData,
                ImageName = result.wDocumentName,
                GiftDescription = result.wGiftDescription,
                Remark = result.wRemark,
                ContactWay = result.wContactWay,
                TelNumber = result.wTelNumber,
                WeChatNumber = result.wWeChatNumber,
                WeChatName = result.wWeChatName,
                WhatsappNumber = result.wWhatsappNumber,
                BirthdaySource = result.wSource,
                IsEdit = this.IsEdit
            };
        }
        #endregion

        #region Set Birthday Gift Result
        public GetBirthdayGiftResult[] SetBirthdayGiftResult(long pUpdBy) {
            return this.BirthdayGiftLst.Select(item => new GetBirthdayGiftResult {
                RowID = item.RowID,
                wBirthdayRid = this.RowID,
                wActionType = item.ActionType,
                wGiftReason = item.GiftReason,
                wGiftDescription = item.GiftDescription,
                wBudgetCurrency = item.BudgetCurrency,
                wBudgetAmt = item.BudgetAmt.Value,
                wCostCurrency = item.CostCurrency,
                wCostAmt = item.CostAmt.Value,
                wContactWay = item.ContactWay,
                wTelNumber = item.TelNumber,
                wWeChatNumber = item.WeChatNumber,
                wWeChatName = item.WeChatName,
                wWhatsappNumber = item.WhatsappNumber,
                wRemark = item.Remark,
                wSource = item.BirthdaySource,
                wCrtBy = pUpdBy,
                wCrtDt = DateTime.Now,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now,
                wStatus = 'A',
            }).ToArray();
        }

        public GetDocumentForVIPResult[] SetBirthdayGiftImageResult(long pUpdBy) {
            return this.BirthdayGiftLst.Where(item => !string.IsNullOrWhiteSpace(item.ImageName)).Select(item => new GetDocumentForVIPResult {
                RowID = item.DocumentRid,
                wRefRID = item.RowID,
                wRefTable = "eBirthdayGift",
                wType = "photo",
                wDocName = item.ImageName,
                wDocExt = Path.GetExtension(item.ImageName),
                wFileData = item.ImageData,
                wDesc = string.Empty,
                wCategory = string.Empty,
                wSysRemark = string.Empty,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now,
                wStatus = 'A',
            }).ToArray();
        }
        #endregion

        private void UpdateBirthdayGiftDate(string oldGiftType, string newGiftType) {
            if (oldGiftType != "002" && newGiftType == "002") {
                var _ratio = ((int)Math.Floor(this.RollingAvgAmt) / 5000) + 1;
                var _budgetAmt = 1000 * _ratio;
                this.BirthdayGiftLst.Foreach(item => {
                    item.BudgetAmt = _budgetAmt;
                    item.CostAmt = _budgetAmt;
                    item.GiftDescription = string.Empty;
                    item.ImageName = null;
                    item.ImageData = null;
                });
            } else if (oldGiftType == "002" && newGiftType != "002") {
                var _budgetAmt = Math.Floor(this.RollingAvgAmt / 10000 * 6000) * this.BudgetRatio;

                this.BirthdayGiftLst.Foreach(item => {
                    item.BudgetAmt = _budgetAmt;
                    item.CostAmt = 0;
                });
            }
        }
    }
}
