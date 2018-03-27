using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.CreditControl.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlContactViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                UcAgentVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlContactViewModel>(TypeKey);

        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CONTACT;
            ModuleTitle = Lang.txtCreditControlContact;

            TitleName = Lang.txtCreditControlContact;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Binding

        private DateTime? __wSolutionExpDate = null;
        public DateTime? wSolutionExpDate {
            get { return __wSolutionExpDate; }
            set {
                Set(() => wSolutionExpDate, ref __wSolutionExpDate, value);
                if (wSolutionExpDate == null) {
                    IsEnabled_wSolutionExtDay = false;
                } else {
                    IsEnabled_wSolutionExtDay = true;
                }
            }
        }

        private bool __IsEnabled_wSolutionExpDate = true;
        public bool IsEnabled_wSolutionExpDate { get { return __IsEnabled_wSolutionExpDate; } set { Set(() => IsEnabled_wSolutionExpDate, ref __IsEnabled_wSolutionExpDate, value); } }

        private bool __IsEnabled_wSolutionExtDay = false;
        public bool IsEnabled_wSolutionExtDay { get { return __IsEnabled_wSolutionExtDay; } set { Set(() => IsEnabled_wSolutionExtDay, ref __IsEnabled_wSolutionExtDay, value); } }


        private GetCreditControlContact_ByRowIDResult _ContactResult;
        public GetCreditControlContact_ByRowIDResult ContactResult {
            get { return _ContactResult; }
            set {
                Set(() => ContactResult, ref _ContactResult, value);
                ContactResult.PropertyChanged -= ContactResult_PropertyChanged;
                ContactResult.PropertyChanged += ContactResult_PropertyChanged;

                if (ContactResult.wSolutionExtDay == 0) {
                    IsEnabled_wSolutionExpDate = true;
                } else {
                    IsEnabled_wSolutionExpDate = false;
                }
            }
        }

        private void ContactResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wSolutionExtDay":
                    if (wSolutionExpDate != null) {
                        ContactResult.wSolutionExpDate = ((DateTime)wSolutionExpDate).AddDays(ContactResult.wSolutionExtDay);
                    }
                    if (ContactResult.wSolutionExtDay == 0) {
                        IsEnabled_wSolutionExpDate = true;
                    } else {
                        IsEnabled_wSolutionExpDate = false;
                    }
                    break;
            }
        }

        //<!--聯絡人-->
        private ObservableCollection<GetCreditControlAgentContactPersonResult> __ContactPersonData;
        public ObservableCollection<GetCreditControlAgentContactPersonResult> ContactPersonData { get { return __ContactPersonData; } set { Set(() => ContactPersonData, ref __ContactPersonData, value); } }

        //<!--貸款-->
        private ObservableCollection<GetCreditControlAgentIOUOutstandingResult> __IOUOutstandingData;
        public ObservableCollection<GetCreditControlAgentIOUOutstandingResult> IOUOutstandingData { get { return __IOUOutstandingData; } set { Set(() => IOUOutstandingData, ref __IOUOutstandingData, value); } }

        //<!--資產-->
        private ObservableCollection<GetCreditControlAgentDocumentResult> __DocumentData;
        public ObservableCollection<GetCreditControlAgentDocumentResult> DocumentData { get { return __DocumentData; } set { Set(() => DocumentData, ref __DocumentData, value); } }

        //<!--聯絡記錄-->
        private ObservableCollection<GetCreditControlAgentContactHistoryResult> __ContactHistoryData;
        public ObservableCollection<GetCreditControlAgentContactHistoryResult> ContactHistoryData { get { return __ContactHistoryData; } set { Set(() => ContactHistoryData, ref __ContactHistoryData, value); } }

        //<!--還款記錄-->
        private ObservableCollection<GetCreditControlAgentIOUReturnResult> __AgentIOUReturnData;
        public ObservableCollection<GetCreditControlAgentIOUReturnResult> AgentIOUReturnData { get { return __AgentIOUReturnData; } set { Set(() => AgentIOUReturnData, ref __AgentIOUReturnData, value); } }


        private List<Share.Models.Option> __LabelItemSource;
        public List<Share.Models.Option> LabelItemSource {
            get {
                if (__LabelItemSource == null) {
                    __LabelItemSource = new List<Share.Models.Option>(Func.Get_ValueSource("CCCONTACTLABEL", false));
                }
                return __LabelItemSource;
            }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel() { IncludeTerminate = "I" };
                    __UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private DateTime? __wAppointmentDateTime;
        public DateTime? wAppointmentDateTime { get { return __wAppointmentDateTime; } set { Set(() => wAppointmentDateTime, ref __wAppointmentDateTime, value); } }

        #endregion

        #region Command

        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param as string));
                }
                return _PopPageCommand;
            }
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(ContactResult.wType)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            SaveData(true);
            base.Run_DelCommand();
        }

        #endregion

        #region Function
        private async void LoadData() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    ContactResult = new GetCreditControlContact_ByRowIDResult() {
                        RowID = -1,
                        wContactDate = DateTime.Now.Date,
                        wStatus = 'A',
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wIOUOutstanding = 0,
                        wIOUOverdue = 0,
                        wIOURefNo = string.Empty,
                        wCurDateTime = Share.Utils.Now,
                        wUpdDt = Share.Utils.Now,
                        wType = "PHONE",
                        wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                        wResponse = string.Empty,
                        wSolution = string.Empty,
                        wRemark = string.Empty,
                        wAppointmentStatus = "NONE",
                        wSolutionExtDay = 0
                    };
                    if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                        UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    GetCreditControlContact_ByRowIDRp _u = await _repository.GetCreditControlContact_ByRowIDAsync(new CreditControlService.GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
                    UcAgentVM.wIsEnabled = false;
                    if (_u.wRecordCount > 0) {
                        ContactResult = _u.wLst;
                        UcAgentVM.wAgentCodeIn = ContactResult.wAgentCodeIn;
                        wAppointmentDateTime = ContactResult.wAppointmentDate;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                        Run_CloseCommand();
                    }
                    break;
            }
        }

        private async void SaveData(bool pDel = false) {

            ContactResult.wShift = LoginInfo.wInputShift.First();
            ContactResult.wUpdBy = base.UpdateUserRid ?? 0;
            if (ContactResult.wAppointmentDate != null && wAppointmentDateTime != null) {
                ContactResult.wAppointmentDate = ((DateTime)ContactResult.wAppointmentDate).Date + (wAppointmentDateTime == null ? ((DateTime)ContactResult.wAppointmentDate).TimeOfDay : ((DateTime)wAppointmentDateTime).TimeOfDay);
            }
            if (wSolutionExpDate == null) {
                ContactResult.wSolutionExtDay = 0;
            }
            ContactResult.wIsNotice = '0';
            ContactResult.wIsFailSolution = '0';
            ContactResult.wIsSolution = '0';
            ContactResult.wResponseStatus = "";
            ContactResult.wIsCreditContract = '0';
            ContactResult.wIsCashCheckNotice = '0';
            ContactResult.wIsCheckNotice = '0';
            ContactResult.wIsPromissoryNote = '0';
            ContactResult.wIsCheck = '0';
            List<GetCreditControlContactDtlResult> _Dtl = new List<GetCreditControlContactDtlResult>();
            int _Seq = 0;
            foreach (Share.Models.Option item in LabelItemSource.Where(q => q.IsSelected == true)) {
                _Dtl.Add(new GetCreditControlContactDtlResult() {
                    wLabel = item.Key,
                    wSeqNo = _Seq,
                    wUpdBy = UpdateUserRid ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8)
                });

                _Seq++;
            }

            SetCreditControlContactRp _rtn = await _repository.SetCreditControlContactAsync(new SetCreditControlContactRt() {
                bActionType = PageActionType.HasFlag(ActionType.INSERT) ? 'I' : pDel ? 'D' : 'U'
                ,
                bMainCompNo = LoginInfo.wCompMainNo
                ,
                pCreditControlContact = new List<GetCreditControlContact_ByRowIDResult>() { ContactResult }.ToArray()
                ,
                pCreditControlContactDtl = _Dtl.ToArray()

            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = ContactResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        private async void Load_ContactPerson(string pAgentCodeIn) {
            GetCreditControlAgentContactPersonRp _u = await _repository.GetCreditControlAgentContactPersonAsync(new GetCreditControlAgentContactPersonRt() { pAgentCodeIn = pAgentCodeIn });

            if (_u.wRecordCount > 0) {
                ContactPersonData = new ObservableCollection<GetCreditControlAgentContactPersonResult>(_u.wLst);
            } else {
                ContactPersonData = null;
            }
        }

        private async void Load_ContactHistory(string pAgentCodeIn) {
            GetCreditControlAgentContactHistoryRp _u = await _repository.GetCreditControlAgentContactHistoryAsync(new GetCreditControlAgentContactHistoryRt() { pAgentCodeIn = pAgentCodeIn, pIsEnded = "", bPageNum = 1, bPageSize = 20 });

            if (_u.wRecordCount > 0) {
                ContactHistoryData = new ObservableCollection<GetCreditControlAgentContactHistoryResult>(_u.wLst);
                if (PageActionType == ActionType.INSERT) {
                    if (ContactHistoryData.FirstOrDefault().wLabel != null) {
                        Set_Label(ContactHistoryData.FirstOrDefault().wLabel);
                    }
                    ContactResult.wResponse = ContactHistoryData.FirstOrDefault().wResponse;
                    ContactResult.wSolution = ContactHistoryData.FirstOrDefault().wSolution;
                    ContactResult.wRemark = ContactHistoryData.FirstOrDefault().wRemark;

                    ContactResult.wFollowDateTime = ContactHistoryData.FirstOrDefault().wFollowDateTime;
                    ContactResult.wAppointmentStatus = ContactHistoryData.FirstOrDefault().wAppointmentStatus;
                    ContactResult.wSolutionExpDate = ContactHistoryData.FirstOrDefault().wSolutionExpDate;
                    wSolutionExpDate = ContactHistoryData.FirstOrDefault().wSolutionExpDate;
                } else {
                    if (ContactHistoryData.Where(q => q.RowID == ContactResult.RowID).FirstOrDefault().wLabel != null) {
                        Set_Label(ContactHistoryData.Where(q => q.RowID == ContactResult.RowID).FirstOrDefault().wLabel);
                    }
                    if (ContactHistoryData.FirstOrDefault().wSolutionExpDate != null) {
                        //記錄原本方案到期日
                        wSolutionExpDate = ((DateTime)ContactHistoryData.FirstOrDefault().wSolutionExpDate).AddDays(0 - ContactHistoryData.FirstOrDefault().wSolutionExtDay);
                    } else {
                        wSolutionExpDate = null;
                    }
                }
            } else {
                ContactHistoryData = null;
                wSolutionExpDate = null;
            }
        }

        private void Set_Label(String pLabel) {
            foreach (string wLabelKey in pLabel.Split(',')) {
                if (LabelItemSource.Where(q => q.Key == wLabelKey).Any()) {
                    LabelItemSource.Where(q => q.Key == wLabelKey).FirstOrDefault().IsSelected = true;
                }
            }
        }

        private async void Load_Document(string pAgentCodeIn) {
            GetCreditControlAgentDocumentRp _u = await _repository.GetCreditControlAgentDocumentAsync(new GetCreditControlAgentDocumentRt() { pAgentCodeIn = pAgentCodeIn, bPageNum = 1, bPageSize = 20 });

            if (_u.wRecordCount > 0) {
                DocumentData = new ObservableCollection<GetCreditControlAgentDocumentResult>(_u.wLst);
            } else {
                DocumentData = null;
            }
        }

        private async void Load_IOUOutstanding(string pAgentCodeIn) {
            GetCreditControlAgentIOUOutstandingRp _u = await _repository.GetCreditControlAgentIOUOutstandingAsync(new GetCreditControlAgentIOUOutstandingRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = 'N', pOverdueOnly = 'N', pPenaltyOnly = 'N', pBadDebtOnly = 'B', bPageNum = 1, bPageSize = 20 });

            if (_u.wRecordCount > 0) {
                IOUOutstandingData = new ObservableCollection<GetCreditControlAgentIOUOutstandingResult>(_u.wLst);
            } else {
                IOUOutstandingData = null;
            }
        }

        private async void Load_AgentIOUReturn(string pAgentCodeIn) {
            GetCreditControlAgentIOUReturnRp _u = await _repository.GetCreditControlAgentIOUReturnAsync(new GetCreditControlAgentIOUOutstandingRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = 'N', bPageNum = 1, bPageSize = 20 });

            if (_u.wRecordCount > 0) {
                AgentIOUReturnData = new ObservableCollection<GetCreditControlAgentIOUReturnResult>(_u.wLst);
            } else {
                AgentIOUReturnData = null;
            }
        }

        private void Pop_Page(string pPage) {
            switch (pPage) {
                case "IOUOutstanding":
                    if (UcAgentVM.wAgentCodeIn != null) {
                        CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = UcAgentVM.wAgentCodeIn, pOverdueOnly = 'N', pPenaltyOnly = 'N', pBadDebtOnly = 'B' }, true);
                    }
                    break;
                case "ContactHistory":
                    if (UcAgentVM.wAgentCodeIn != null) {
                        CreatePopup(typeof(CCAgentContactHistoryView), "", new AgentCreditControlModel() { bAgentCodeIn = UcAgentVM.wAgentCodeIn }, true);
                    }
                    break;
                case "AgentIOUReturn":
                    if (UcAgentVM.wAgentCodeIn != null) {
                        CreatePopup(typeof(CCAgentIOUReturnView), "", new AgentCreditControlModel() { bAgentCodeIn = UcAgentVM.wAgentCodeIn, pIncludeSubsidiary = 'N' }, true);
                    }
                    break;

            }
        }


        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                ContactResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                if (PageActionType.HasFlag(ActionType.INSERT)) {
                    ContactResult.wContactPersonRID = -1;
                }

                if (UcAgentVM.wAgentCodeIn != null) {
                    Load_ContactPerson(ContactResult.wAgentCodeIn);
                    Load_ContactHistory(ContactResult.wAgentCodeIn);
                    Load_Document(ContactResult.wAgentCodeIn);
                    Load_IOUOutstanding(ContactResult.wAgentCodeIn);
                    Load_AgentIOUReturn(ContactResult.wAgentCodeIn);
                } else {
                    LoadData();
                    ContactHistoryData = null;
                    ContactPersonData = null;
                    IOUOutstandingData = null;
                    DocumentData = null;
                    AgentIOUReturnData = null;

                    foreach (Share.Models.Option item in LabelItemSource) {
                        item.IsSelected = false;
                    }
                }

            }

        }

        #endregion


    }

}