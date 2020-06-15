using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class CRMLookUpDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMLookUpDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private GetLookUpLstResult __oldLookUpResult = new GetLookUpLstResult { wStatus = 'A', wCanEdit = 'N', wCanSelect = 'N' };
        private GetLookUpLstResult __lookUpResult;
        public GetLookUpLstResult LookUpResult {
            get { return __lookUpResult ?? (__lookUpResult = new GetLookUpLstResult { wStatus = 'A', wCanEdit = 'N', wCanSelect = 'N' }); }
            set { Set(() => LookUpResult, ref __lookUpResult, value); }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private ReadOnlyObservableCollection<Option> __lookupTypeLst;
        public ReadOnlyObservableCollection<Option> LookupTypeLst {
            get { return __lookupTypeLst; }
            set { Set(() => LookupTypeLst, ref __lookupTypeLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __statusLst;
        public ReadOnlyObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __languageLst;
        public ReadOnlyObservableCollection<Option> LanguageLst {
            get { return __languageLst; }
            set { Set(() => LanguageLst, ref __languageLst, value); }
        }

        private Option __selectedLookupType;
        public Option SelectedLookupType {
            get { return __selectedLookupType; }
            set {
                Set(() => SelectedLookupType, ref __selectedLookupType, value);
                LookUpResult.wType = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __lookupTypeName;
        public string LookupTypeName {
            get { return __lookupTypeName; }
            set { Set(() => LookupTypeName, ref __lookupTypeName, value); }
        }

        private bool __canEdit;
        public bool CanEdit {
            get { return __canEdit; }
            set { Set(() => CanEdit, ref __canEdit, value); }
        }

        private bool __canSelect;
        public bool CanSelect {
            get { return __canSelect; }
            set { Set(() => CanSelect, ref __canSelect, value); }
        }

        private int? __sequenceNo;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private bool __isEnable = true;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public CRMLookUpDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMLOOKUPDTL;
            ModuleTitle = "CRMLOOKUPDTL";
            TitleName = Lang.typeCRMLOOKUPDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetLookUpLstResult>;
                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                LookUpResult.wSeqNo = (short)(SequenceNo.Value);
                __oldLookUpResult.wSeqNo = (short)(SequenceNo.Value);
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldLookUpResult = (GetLookUpLstResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                LookUpResult.wLangCd = string.Equals(__oldLookUpResult.wLangCd, "zh-TW", StringComparison.OrdinalIgnoreCase) ? "zh-TW" : "en-GB";
                LookUpResult.wType = __oldLookUpResult.wType;
                LookUpResult.wCode = __oldLookUpResult.wCode;
                LookUpResult.wParentCode = __oldLookUpResult.wParentCode;
                LookUpResult.wTitle = __oldLookUpResult.wTitle;
                LookUpResult.wDescr = __oldLookUpResult.wDescr;
                LookUpResult.wCanEdit = __oldLookUpResult.wCanEdit;
                LookUpResult.wCanSelect = __oldLookUpResult.wCanSelect;
                LookUpResult.wStatus = __oldLookUpResult.wStatus;
                LookUpResult.wSeqNo = __oldLookUpResult.wSeqNo;

                SequenceNo = __oldLookUpResult.wSeqNo;
                CanEdit = __oldLookUpResult.wCanEdit == 'Y';
                CanSelect = __oldLookUpResult.wCanSelect == 'Y';
                SelectedLookupType = this.LookupTypeLst.FirstOrDefault(item => item.Key == __oldLookUpResult.wType);

                UcUpdatedbyVM.IsShow = true;
                UcUpdatedbyVM.wCreateDate = __oldLookUpResult.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = __oldLookUpResult.wCreatedByCName;
                UcUpdatedbyVM.wUpdDt = __oldLookUpResult.wUpdDt;
                UcUpdatedbyVM.wUpdByCName = __oldLookUpResult.wUpdByCName;

                IsEnable = false;
                IsActive = __oldLookUpResult.wStatus == 'A' && __oldLookUpResult.wCanEdit == 'Y';
                Set_CommandEnable(CommandLst.SaveCommand, IsActive);
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //種類
            if (SelectedLookupType == null && !string.IsNullOrWhiteSpace(LookupTypeName)) {
                SelectedLookupType = LookupTypeLst?.FirstOrDefault(item => item.Title == LookupTypeName);
                if (SelectedLookupType == null) {
                    LookupTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wType)));
                    return false;
                }
            }

            if (string.IsNullOrWhiteSpace(LookUpResult.wType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.msgTypeError)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(LookUpResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wCode)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(LookUpResult.wLangCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wLangCd)));
                return false;
            }

            if (string.IsNullOrWhiteSpace(LookUpResult.wTitle)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wTitle)));
                return false;
            }

            if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wSeqNo)));
                return false;
            }

            if (!new[] { 'A', 'T' }.Contains(LookUpResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetLookUpRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetLookUpResult {
                             wType = LookUpResult.wType,
                             wCode = LookUpResult.wCode,
                             wParentCode = LookUpResult.wParentCode.IsNull(string.Empty),
                             wLangCd = LookUpResult.wLangCd,
                             wTitle = LookUpResult.wTitle,
                             wDescr = LookUpResult.wDescr.IsNull(string.Empty),
                             wSeqNo = (short)(SequenceNo.Value),
                             wStatus = LookUpResult.wStatus,
                             wCanEdit = CanEdit ? 'Y' : 'N',
                             wCanSelect = CanSelect ? 'Y' : 'N',
                             wUpdBy = pUpdBy,
                             wUpdDt = DateTime.Now,
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetLookUp(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LookUp", ParamIn.bActionType.ToString(), Lang.global_msgRecordExist));
                    } else {
                        Run_CloseCommand();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LookUp", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }

                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareLookUp();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        private async Task LoadDropDownData() {
            try {
                var _typeLst = await Task.Run(() => this.GetTypeLst());
                LookupTypeLst = new ReadOnlyObservableCollection<Option>(_typeLst);

                var _statusLst = new ObservableCollection<Option>(CRMStatusOptionLst.Options.Select(result => new Option { Title = result.Title, Key = result.Key }));
                StatusLst = new ReadOnlyObservableCollection<Option>(_statusLst);

                LanguageLst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option> {
                    new Option { Title = "zh-TW", Key = "zh-TW" },
                    new Option { Title = "en-GB", Key = "en-GB" }
                });
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> GetTypeLst() {
            var _rt = new GetLookUpTypeRt { pStatus = ' ' };
            var _rp = __repository.GetLookUpType(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wType, Key = item.wType.ToString() }));

            return _lst;
        }

        private bool CompareLookUp() {
            char wCanEdit = CanEdit == true ? 'Y' : 'N';
            char wCanSelect = CanSelect == true ? 'Y' : 'N';

            if (wCanEdit != __oldLookUpResult.wCanEdit)
                return true;

            if (wCanSelect != __oldLookUpResult.wCanSelect)
                return true;

            if (LookUpResult.wCode != __oldLookUpResult.wCode)
                return true;

            if (LookUpResult.wDescr != __oldLookUpResult.wDescr)
                return true;

            if (SequenceNo != __oldLookUpResult.wSeqNo)
                return true;

            if (LookUpResult.wStatus != __oldLookUpResult.wStatus)
                return true;

            if (LookUpResult.wTitle != __oldLookUpResult.wTitle)
                return true;

            if (LookUpResult.wParentCode != __oldLookUpResult.wParentCode)
                return true;

            if (!string.Equals(LookUpResult.wLangCd, __oldLookUpResult.wLangCd, StringComparison.OrdinalIgnoreCase))
                return true;

            if (LookUpResult.wType != __oldLookUpResult.wType)
                return true;

            return false;
        }
    }
}