
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Model;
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
        private IVIPRepository __repository;
        private BirthdayDtlViewModel __cloneBirthday; // edit時的copy備份，用於cancel edit恢復原數據

        private BirthdayDtlViewModel() {
            __repository = new VIPRepository();
        }

        /// <summary>
        /// 客戶生日資料
        /// </summary>
        /// <param name="pRowID">eBirthday.RowID</param>
        /// <param name="pVIPPersonRid">mVIPPerson.RowID</param>
        /// <param name="pYear">生日年份</param>
        /// <param name="pIsLeapMonth">是否閏月生日</param>
        public BirthdayDtlViewModel(long pRowID, long pVIPPersonRid, int pYear, char pIsLeapMonth) : this() {
            this.RefNo = $"B{pRowID}";
            this.RowID = pRowID;
            this.VIPPersonRid = pVIPPersonRid;
            this.Year = pYear;
            this.IsLeapMonth = pIsLeapMonth;
        }

        // 編號
        [JsonIgnore]
        public string RefNo { get; }

        // eBirthday.RowID
        [JsonIgnore]
        public long RowID { get; }

        // mVIPPerson.RowID
        [JsonIgnore]
        public long VIPPersonRid { get; }

        // 生日年份
        [JsonIgnore]
        public int Year { get; }

        // 是否閏月生日
        [JsonIgnore]
        public char IsLeapMonth { get; }

        /// <summary>
        /// 此日期是用來計算平均轉碼
        /// </summary>
        [JsonIgnore]
        public DateTime BirthdayOfThisYear { get; set; }

        private bool __isEditabled = true;
        [JsonIgnore]
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        [JsonIgnore]
        public bool IsEdit {
            get { return __isEdit; }
            set {
                this.SetValue(ref __isEdit, value);
                if (!value) {
                    this.__cloneBirthday = null;
                }
            }
        }

        private bool __isBusy;
        [JsonIgnore]
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        // 是否顯示生日禮物
        private bool __isGiftDetailVisible;
        [JsonIgnore]
        public bool IsGiftDetailVisible {
            get { return __isGiftDetailVisible; }
            set { this.SetValue(ref __isGiftDetailVisible, value); }
        }

        // 禮物類別
        private string __giftType;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtBirthdayGiftType))]
        public string GiftType {
            get { return __giftType; }
            set {
                if (this.SetValue(ref __giftType, value))
                    // 根據不同的禮物類型，設定Gift的默認值
                    this.UpdateBirthdayGiftDate(value);
            }
        }

        // 戶口（不可修改）
        private string __agentCodeIn;
        [JsonIgnore]
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { this.SetValue(ref __agentCodeIn, value); }
        }

        private string __agentCode_display;
        [JsonIgnore]
        public string AgentCode_Display {
            get { return __agentCode_display; }
            set { this.SetValue(ref __agentCode_display, value); }
        }

        private string __agentName;
        [JsonIgnore]
        public string AgentName {
            get { return __agentName; }
            set { this.SetValue(ref __agentName, value); }
        }

        // 戶口身份
        private string __agentIdentity;
        [JsonIgnore]
        public string AgentIdentity {
            get { return __agentIdentity; }
            set { this.SetValue(ref __agentIdentity, value); }
        }

        // 客戶姓名
        private string __personName;
        [JsonIgnore]
        public string PersonName {
            get { return __personName; }
            set { this.SetValue(ref __personName, value); }
        }

        // 關係
        private string __relationship;
        [JsonIgnore]
        public string Relationship {
            get { return __relationship; }
            set { this.SetValue(ref __relationship, value); }
        }

        // 授權人
        private string __authorizerName;
        [JsonIgnore]
        public string AuthorizerName {
            get { return __authorizerName; }
            set { this.SetValue(ref __authorizerName, value); }
        }

        // 慶生日期為新曆/農曆
        private bool __isChineseCalendar;
        [JsonIgnore]
        public bool IsChineseCalendar {
            get { return __isChineseCalendar; }
            set { this.SetValue(ref __isChineseCalendar, value); }
        }

        // 慶生日期（VIP客戶資料設定）
        private DateTime? __birthday;
        [JsonIgnore]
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
        private decimal? __budgetRatio;
        [JsonIgnore]
        public decimal? BudgetRatio {
            get { return __budgetRatio; }
            set { this.SetValue(ref __budgetRatio, value); }
        }

        // 客戶狀態
        private char __vipPersonStatus;
        [JsonIgnore]
        public char VIPPersonStatus {
            get { return __vipPersonStatus; }
            set { this.SetValue(ref __vipPersonStatus, value); }
        }

        // 三月平均轉碼數
        private decimal __rollingAvgAmt;
        [JsonIgnore]
        public decimal RollingAvgAmt {
            get { return __rollingAvgAmt; }
            set { this.SetValue(ref __rollingAvgAmt, value); }
        }

        // 欠M數
        private decimal __creditAmt;
        [JsonIgnore]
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
                // 未批核不允許發送禮物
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
                    // 送禮默認為當天送出
                    if (value == "Y")
                        this.PresetGiftDt = DateTime.Today;
                }
            }
        }

        private string __smsStatus;
        [JsonIgnore]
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

        // 跟進部門
        private long? __followDeptRid;
        public long? FollowDeptRid {
            get { return __followDeptRid; }
            set {
                this.SetValue(ref __followDeptRid, value);

                // 跟進組別
                var _lst = this.AgentFollowLst?.Where(item => item.wDeptRid == value)
                                               .GroupBy(item => new { item.wTeamRid, item.wTeamName })
                                               .Select(item => new Option { KeyID = item.Key.wTeamRid, Title = item.Key.wTeamName });

                this.FollowTeamLst.Clear();
                this.FollowTeamLst.AddRange(_lst);

                // 跟進組可以為空
                if (this.FollowTeamLst.Count > 0)
                    this.FollowTeamLst.Insert(0, new Option { KeyID = 0, Title = string.Empty });
            }
        }

        // 部門綁定到客戶頭像顏色，不要刪除此屬性
        private Option __followDept;
        [JsonIgnore]
        public Option FollowDept {
            get { return __followDept; }
            set { this.SetValue(ref __followDept, value); }
        }

        // 跟進組別
        public long? FollowTeamRid => FollowTeam?.KeyID;

        // 跟進組別排序
        public string FollowTeamName => FollowTeam?.Title;

        private Option __followTeam;
        [JsonIgnore]
        public Option FollowTeam {
            get { return __followTeam; }
            set {
                this.SetValue(ref __followTeam, value);

                // 更新跟進人
                this.FollowUsrLst.Clear();
                this.FollowUsrLst.AddRange(this.AgentFollowLst?.Where(item => item.wTeamRid == value?.KeyID).Select(item => new Option { KeyID = item.wUsrRid, Title = item.wUsrName }));

                // 跟進人可以為空
                if (this.FollowUsrLst.Count > 0)
                    this.FollowUsrLst.Insert(0, new Option { KeyID = 0, Title = string.Empty });
            }
        }

        private ObservableCollection<Option> __followTeamLst;
        [JsonIgnore]
        public ObservableCollection<Option> FollowTeamLst {
            get { return __followTeamLst ?? (__followTeamLst = new ObservableCollection<Option>()); }
        }

        // 跟進人
        public long? FollowUsrRid => FollowUsr?.KeyID;

        // 跟進人排序
        public string FollowUsrName => FollowUsr?.Title;

        private Option __followUsr;
        [JsonIgnore]
        public Option FollowUsr {
            get { return __followUsr; }
            set { this.SetValue(ref __followUsr, value); }
        }

        private ObservableCollection<Option> __followUsrLst;
        [JsonIgnore]
        public ObservableCollection<Option> FollowUsrLst {
            get { return __followUsrLst ?? (__followUsrLst = new ObservableCollection<Option>()); }
        }

        private string __updBy;
        [JsonIgnore]
        public string UpdBy {
            get { return __updBy; }
            set { this.SetValue(ref __updBy, value); }
        }

        private DateTime __updDt;
        [JsonIgnore]
        public DateTime UpdDt {
            get { return __updDt; }
            set { this.SetValue(ref __updDt, value); }
        }

        // 戶口下的所有跟進組別、跟進人
        private ReadOnlyCollection<GetAgentFollowForVIPResult> __agentFollowLst;
        [JsonIgnore]
        public ReadOnlyCollection<GetAgentFollowForVIPResult> AgentFollowLst {
            get { return __agentFollowLst; }
            set {
                this.SetValue(ref __agentFollowLst, value);
                // 跟進組別
                this.FollowTeamLst.Clear();
                this.FollowTeamLst.AddRange(this.AgentFollowLst?.Where(item => item.wDeptRid == this.FollowDeptRid).GroupBy(item => new { item.wTeamRid, item.wTeamName }).Select(item => new Option { KeyID = item.Key.wTeamRid, Title = item.Key.wTeamName }));

                // 跟進組可以為空
                if (this.FollowTeamLst.Count > 0)
                    this.FollowTeamLst.Insert(0, new Option { KeyID = 0, Title = string.Empty });
            }
        }

        private ObservableCollection<BirthdayGiftDtlViewModel> __birthdayGiftLst;
        public ObservableCollection<BirthdayGiftDtlViewModel> BirthdayGiftLst {
            get { return __birthdayGiftLst ?? (__birthdayGiftLst = new ObservableCollection<BirthdayGiftDtlViewModel>()); }
        }

        public IMChatModel __chatContext;
        public IMChatModel ChatContext {
            get { return __chatContext ?? (__chatContext = new IMChatModel()); }
        }

        public void OnLoaded() {
            this.LoadData(this.RowID, this.BirthdayOfThisYear);
        }

        #region LoadData
        private async void LoadData(long pBirthdayRid, DateTime pBirthday) {
            try {
                var _rp = await Task.Run(() => this.LoadBirthdayGift(pBirthdayRid, pBirthday));

                this.LoadBirthdayGiftCallback(_rp);
            } catch (Exception e) {
                Message.Show(DialogType.Error, e.Message);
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
            if (_rp?.msg == "OK") {
                this.BirthdayGiftLst.Clear();
                this.__cloneBirthday?.BirthdayGiftLst.Clear();

                if (_rp.wLst?.Length > 0) {
                    this.BirthdayGiftLst.AddRange(_rp.wLst.Select(result => this.ConvertToBirthdayGiftModel(result)));

                    // 展開sub record前Click Edit，此時是沒有BirthdayGift，所以此處如果需要Copy一下備份
                    if (this.IsEdit)
                        this.__cloneBirthday?.BirthdayGiftLst.AddRange(_rp.wLst.Select(result => this.ConvertToBirthdayGiftModel(result)));
                }
            } else {
                if (_rp != null)
                    Message.Show(DialogType.Error, _rp.msg);
            }

        }

        private BirthdayGiftDtlViewModel ConvertToBirthdayGiftModel(GetBirthdayGiftLstResult result) {
            return new BirthdayGiftDtlViewModel(result.RowID, result.wBirthdayRid ?? 0, result.wDocumentRid, result.wActionType) {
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

        #region Set Birthday Result
        public GetBirthdayResult[] SetBirthdayResult(long pUpdBy) {
            return new[] {
                new GetBirthdayResult {
                    RowID = this.RowID,
                    wVIPPersonRid = this.VIPPersonRid,
                    wYear = this.Year,
                    wIsLeapMonth = this.IsLeapMonth,
                    wGiftType = this.GiftType,
                    wIsPushWeChat = this.IsPushWeChat ? 'Y' : 'N',
                    wIsRefusedContact = this.IsRefusedContact,
                    wPresetGiftDt = this.PresetGiftDt,
                    wCreditAmt = this.CreditAmt,
                    wRegion = this.Region,
                    wFollowDeptRid = this.FollowDeptRid,
                    wFollowTeamRid = this.FollowTeamRid,
                    wFollowUsrRid = this.FollowUsrRid,
                    wApprovedStatus = this.ApprovedStatus,
                    wGiftStatus = this.GiftStatus,
                    wSMSStatus = this.SMSStatus,
                    wCrtBy = pUpdBy,
                    wCrtDt = DateTime.Now,
                    wUpdBy = pUpdBy,
                    wUpdDt = DateTime.Now,
                    wStatus = 'A',
                }
            };
        }

        public GetBirthdayGiftResult[] SetBirthdayGiftResult(long pUpdBy) {
            return this.BirthdayGiftLst.Select(item => new GetBirthdayGiftResult {
                RowID = item.RowID,
                wBirthdayRid = this.RowID,
                wActionType = item.ActionType,
                wGiftReason = item.GiftReason,
                wGiftDescription = item.GiftDescription,
                wBudgetCurrency = item.BudgetCurrency,
                wBudgetAmt = item.BudgetAmt,
                wCostCurrency = item.CostCurrency,
                wCostAmt = item.CostAmt,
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
            return this.BirthdayGiftLst.Where(item => !string.IsNullOrWhiteSpace(item.ImageName) && item.ImageData?.Length > 0).Select(item => new GetDocumentForVIPResult {
                RowID = item.DocumentRid,
                wRefRID = item.RowID,
                wRefTable = "eBirthdayGift",
                wType = "photo",
                wDocName = item.ImageName,
                wDocExt = Path.GetExtension(item.ImageName),
                wFileData = item.DocumentRid > 0 ? null : item.ImageData, // 沒有修改過圖片，不需要重新上傳一次
                wDesc = string.Empty,
                wCategory = string.Empty,
                wSysRemark = string.Empty,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now,
                wStatus = 'A',
                wRecordState = item.DocumentRid > 0 ? "U" : "I"
            }).ToArray();
        }
        #endregion

        private void UpdateBirthdayGiftDate(string newGiftType) {
            if (newGiftType == "001") { // 不送禮
                this.BirthdayGiftLst.Foreach(item => {
                    item.BudgetAmt = 0M;
                    item.CostAmt = 0M;
                    item.GiftReason = string.Empty;
                    item.GiftDescription = string.Empty;
                    item.ImageName = null;
                    item.ImageData = null;
                });
            } else if (newGiftType == "002") {// 送禮券
                var _ratio = ((int)Math.Floor(this.RollingAvgAmt) / 5000) + 1;
                var _budgetAmt = 1000 * _ratio;
                this.BirthdayGiftLst.Foreach(item => {
                    item.BudgetAmt = _budgetAmt;
                    item.CostAmt = _budgetAmt;
                    item.GiftDescription = string.Empty;
                    item.ImageName = null;
                    item.ImageData = null;
                });
            } else if (newGiftType == "003") { // 送禮物
                var _budgetAmt = this.BudgetRatio.HasValue ? Math.Floor(this.RollingAvgAmt / 10000 * 6000) * this.BudgetRatio : default(decimal?);

                this.BirthdayGiftLst.Foreach(item => {
                    item.BudgetAmt = _budgetAmt;
                    item.CostAmt = 0;
                });
            }
        }

        // 備份緩存
        public void Clone() {
            var _cloneBirthday = new BirthdayDtlViewModel(this.RowID, this.VIPPersonRid, this.Year, this.IsLeapMonth);
            Share.Utils.CopyClassProperties(this, ref _cloneBirthday);
            _cloneBirthday.BirthdayGiftLst.Clear();
            _cloneBirthday.BirthdayGiftLst.AddRange(this.BirthdayGiftLst.Select(item => {
                var _cloneGift = new BirthdayGiftDtlViewModel(item.RowID, item.BirthdayRid, item.DocumentRid, item.ActionType);
                Share.Utils.CopyClassProperties(item, ref _cloneGift);
                _cloneGift.ImageData = item.ImageData;
                return _cloneGift;
            }));

            this.__cloneBirthday = _cloneBirthday;
        }

        // 恢復修改前的值
        public void Restore() {
            if (this.__cloneBirthday != null) {
                var _cloneBirthday = this;
                Share.Utils.CopyClassProperties(this.__cloneBirthday, ref _cloneBirthday);
                _cloneBirthday.BirthdayGiftLst.Clear();
                _cloneBirthday.BirthdayGiftLst.AddRange(this.__cloneBirthday.BirthdayGiftLst.Select(item => {
                    var _cloneGift = new BirthdayGiftDtlViewModel(item.RowID, item.BirthdayRid, item.DocumentRid, item.ActionType);
                    Share.Utils.CopyClassProperties(item, ref _cloneGift);
                    _cloneGift.ImageData = item.ImageData;
                    return _cloneGift;
                }));

                this.FollowTeam = this.FollowTeamLst.FirstOrDefault(item => item.KeyID == this.__cloneBirthday.FollowTeamRid);
                this.FollowUsr = this.FollowUsrLst.FirstOrDefault(item => item.KeyID == this.__cloneBirthday.FollowUsrRid);
            }
        }

        public bool IsPropertyChanged() {
            if (this.IsEdit && this.__cloneBirthday != null) {
                var _oldValue = JsonConvert.SerializeObject(this.__cloneBirthday);
                var _newValue = JsonConvert.SerializeObject(this);

                return _oldValue != _newValue;
            } else {
                return false;
            }
        }
    }

    class Message : Base.ViewModel.ViewModelBase {
        public static void Show(DialogType pDialogType, string pMessage) {
            _default.ShowMessage(pDialogType, pMessage);
        }

        private Message() { }

        private static Message _default = new Message();
    }
}
