using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace RollsMary.Others.ViewModel {

    public class OfflineOADtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (__UcCompanyVM != null) {
                __UcCompanyVM.Cleanup();
            }
            if (__UcDateVM_Cage != null) {
                __UcDateVM_Cage.Cleanup();
            }
            if (__UcAmountVM != null) {
                __UcAmountVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OfflineOADtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Properties
        private List<RollSourceModel> __IOUSourceOptList = new List<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource);
        private GetOfflineOAResult __offlineOAData;
        private string __IOUType = "IOU";
        private bool __isReturnRecord;
        private GetOfflineOAResult __oldOfflineOAData;
        private IOthersRepository __repository;
        private string __returnType;
        private string __rollSource;
        private char? __shift = (LoginInfo.wInputShift ?? "").FirstOrDefault();
        private string __tranType = "IO";
        private UcAmountViewModel __UcAmountVM;
        private UcCompanyViewModel __UcCompanyVM;
        private UcDateViewModel __UcDateVM_Cage;
        #endregion Private Properties

        #region Constructor
        public OfflineOADtlViewModel(IOthersRepository pRepository) {
            __repository = pRepository;
        }

        #endregion Constructor

        #region Public Properties
        public List<RollSourceModel> IOUSourceOptList {
            get { return __IOUSourceOptList; }
            set { Set(() => IOUSourceOptList, ref __IOUSourceOptList, value); }
        }

        public GetOfflineOAResult OfflineOAData {
            get { return __offlineOAData; }
            set { Set(() => OfflineOAData, ref __offlineOAData, value); }
        }

        public string IOUType {
            get { return __IOUType; }
            set {
                Set(() => IOUType, ref __IOUType, value);

                switch (value) {
                    case "IOU":
                        IOUSourceOptList = new List<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource);
                        break;

                    case "HOLD_STORE":
                        IOUSourceOptList = new List<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource_Hold_Store);
                        break;

                    case "HOLD_COMM":
                        IOUSourceOptList = new List<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource_Hold_Comm);
                        break;

                    case "HOLD_MAXIOU":
                        IOUSourceOptList = new List<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource);
                        break;
                }
            }
        }

        public bool IsReturnRecord {
            get { return __isReturnRecord; }
            set {
                Set(() => IsReturnRecord, ref __isReturnRecord, value);
                RaisePropertyChanged("txtDate");
            }
        }

        public string ReturnType {
            get { return __returnType; }
            set { Set(() => ReturnType, ref __returnType, value); }
        }

        public string RollSource {
            get { return __rollSource; }
            set { Set(() => RollSource, ref __rollSource, value); }
        }

        public char? Shift {
            get { return __shift; }
            set { Set(() => Shift, ref __shift, value); }
        }

        public string TranType {
            get { return __tranType; }
            set {
                Set(() => TranType, ref __tranType, value);
                ChangeTranType();
            }
        }

        public string txtDate {
            get { return IsReturnRecord ? Lang.txtReturnDateTime : Lang.txtIOUTime; }
        }

        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { wTxtAmount = Lang.global_txtTotalAmount };
                }
                return __UcAmountVM;
            }
        }

        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel() {
                        IsShowAllCompany = false,
                        IsShowLocation = false,
                        IsShowCurrCode = false,
                        IsShowComp = false,
                        IsShowAllLocation = false,
                        IsShowDropDownComp = true,
                        VisCompText = Visibility.Collapsed
                    };
                    __UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return __UcCompanyVM;
            }
        }

        public UcDateViewModel UcDateVM_Cage {
            get {
                if (__UcDateVM_Cage == null) {
                    __UcDateVM_Cage = new UcDateViewModel() { IsShowDate = true };
                    __UcDateVM_Cage.wDate = LoginInfo.wInputDate;
                    __UcDateVM_Cage.IsShowDateText = false;
                }
                return __UcDateVM_Cage;
            }
        }

        #endregion Public Properties

        #region Public Function
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareData();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(OfflineOAData.wOARefNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtOARefNo)));
                return false;
            }
            if (string.IsNullOrEmpty(OfflineOAData.wRefNo)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtRefNo)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public async override void Preload() {
            DateTime _curDateTime = DateTime.UtcNow.AddHours(8);
            OfflineOAData = new GetOfflineOAResult() { wCurDateTime = _curDateTime };
            __oldOfflineOAData = new GetOfflineOAResult() { wCurDateTime = _curDateTime };

            if (ParamIn != null) {
                PageActionType = ParamIn.bActionType;
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE) && (ParamIn.bData as GetOfflineOALstResult) != null) {
                await LoadData((ParamIn.bData as GetOfflineOALstResult).RowID);

                GetOfflineOAResult temp = new GetOfflineOAResult();
                RollsMary.Share.Utils.CopyClassProperties(OfflineOAData, ref temp);
                __oldOfflineOAData = temp;
            }

            base.Preload();
        }

        public async override void Run_SaveCommand() {
            try {
                bool _isNoError = await SaveResults();
                if (_isNoError) {
                    if (PageActionType == ActionType.INSERT) {
                        PageActionType = ActionType.UPDATE;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                Run_CloseCommand();
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OFFLINEOADTL;
            ModuleTitle = Lang.typeOfflineOADTL_Core;
            TitleName = Lang.typeOfflineOADTL_Core;
            base.Set_ViewModel();
        }

        #endregion Public Function

        #region Private Function
        private void ChangeTranType() {
            if (TranType.LastOrDefault() == 'R') {
                IsReturnRecord = true;
            } else {
                IsReturnRecord = false;
                OfflineOAData.wPenaltyRtnAmount = 0;
                ReturnType = string.Empty;
            }
        }

        private bool CompareData() {
            if (OfflineOAData.wOARefNo != __oldOfflineOAData.wOARefNo ||
                UcCompanyVM.wCompNo != __oldOfflineOAData.wCompNo ||
                UcCompanyVM.wCageCodeIn != __oldOfflineOAData.wCageCodeIn ||
                TranType != __oldOfflineOAData.wTranType ||
                IOUType != __oldOfflineOAData.wIOUType ||
                UcDateVM_Cage.wDate != __oldOfflineOAData.wDate ||
                OfflineOAData.wCurDateTime != __oldOfflineOAData.wCurDateTime ||
                Shift != __oldOfflineOAData.wShift ||
                OfflineOAData.wRefNo != __oldOfflineOAData.wRefNo ||
                UcAmountVM.wCurrCode != __oldOfflineOAData.wCurrCode ||
                UcAmountVM.wAmount != __oldOfflineOAData.wAmount ||
                OfflineOAData.wPenaltyRtnAmount != __oldOfflineOAData.wPenaltyRtnAmount ||
                ReturnType != __oldOfflineOAData.wReturnType)
                return true;
            return false;
        }

        private async Task LoadData(long pRowID) {
            try {
                GetOfflineOARt _rt = new GetOfflineOARt() {
                    pRowID = pRowID
                };
                GetOfflineOARp _u = await __repository.GetOfflineOAAsync(_rt);

                if (_u.msg == "OK") {
                    OfflineOAData = _u.wLst.FirstOrDefault();

                    IsReturnRecord = OfflineOAData.wTranType.LastOrDefault() == 'R';
                    UcCompanyVM.wCageCodeIn = OfflineOAData.wCageCodeIn;
                    TranType = OfflineOAData.wTranType;
                    IOUType = OfflineOAData.wIOUType;
                    UcDateVM_Cage.wDate = OfflineOAData.wDate;
                    Shift = OfflineOAData.wShift;
                    UcAmountVM.wCageCodeIn = OfflineOAData.wCageCodeIn;
                    UcAmountVM.wCurrCode = OfflineOAData.wCurrCode;
                    UcAmountVM.wAmount = OfflineOAData.wAmount;
                    ReturnType = OfflineOAData.wReturnType;
                    RollSource = OfflineOAData.wRollSource;

                    if (IsReturnRecord)
                        IOUSourceOptList = new List<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource_All);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private async Task<bool> SaveResults() {
            try {
                SetOfflineOAData();

                GetOfflineOAResult[] _lst = new GetOfflineOAResult[1];
                _lst[0] = OfflineOAData;
                SetOfflineOARt _rt = new SetOfflineOARt() {
                    pLst = _lst,
                    bMainCompNo = LoginInfo.wCompNo
                };
                SetOfflineOARp _rp = await __repository.SetOfflineOAAsync(_rt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0 && PageActionType == ActionType.INSERT)
                        OfflineOAData.RowID = (long)_rp.wLst.Select(q => q.RowID).FirstOrDefault();

                    GetOfflineOAResult temp = new GetOfflineOAResult();
                    RollsMary.Share.Utils.CopyClassProperties(OfflineOAData, ref temp);
                    __oldOfflineOAData = temp;

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
            return true;
        }

        private void SetOfflineOAData() {
            OfflineOAData.wCompNo = UcCompanyVM.wCompNo;
            OfflineOAData.wCageCodeIn = UcCompanyVM.wCageCodeIn;
            OfflineOAData.wTranType = TranType;
            OfflineOAData.wIOUType = IOUType;
            OfflineOAData.wDate = (DateTime)UcDateVM_Cage.wDate;
            OfflineOAData.wShift = (char)Shift;
            OfflineOAData.wCurrCode = UcAmountVM.wCurrCode;
            OfflineOAData.wAmount = UcAmountVM.wAmount;
            OfflineOAData.wReturnType = ReturnType ?? string.Empty;
            OfflineOAData.wRollSource = RollSource;
            OfflineOAData.wStatus = 'O';
            OfflineOAData.wPeriodCodeIn = OfflineOAData.wPeriodCodeIn ?? LoginInfo.wPeriodCodeIn;
            OfflineOAData.wUpdBy = base.UpdateUserRid ?? 0;
            OfflineOAData.wUpdDt = DateTime.UtcNow.AddHours(8);
            OfflineOAData.RecordState = Utils.ParseActionType(PageActionType).ToString();
        }

        #endregion Private Function
    }
}