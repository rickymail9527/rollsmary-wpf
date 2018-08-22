using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class CRMLookUpDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMLookUpDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        private GetLookUpResult _oldLookUpResult;
        #endregion private properties

        private ObservableCollection<Option> _wtypeLst;
        public ObservableCollection<Option> WTypeLst {
            get { return this._wtypeLst; }
            set {
                Set(() => WTypeLst, ref _wtypeLst, value);
            }
        }

        private bool __isCanEdit;
        public bool IsCanEdit {
            get { return this.__isCanEdit; }
            set {
                this.__isCanEdit = value;
                RaisePropertyChanged("IsCanEdit");
            }
        }

        private bool __isCanSelect;
        public bool IsCanSelect {
            get { return this.__isCanSelect; }
            set {
                this.__isCanSelect = value;
                RaisePropertyChanged("IsCanSelect");
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return this.__isEnable; }
            set {
                this.__isEnable = value;
                RaisePropertyChanged("IsEnable");
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
            }
        }

        private ObservableCollection<Option> _languageLst;
        public ObservableCollection<Option> LanguageLst {
            get { return _languageLst; }
            set {
                Set(() => LanguageLst, ref _languageLst, value);
            }
        }

        private GetLookUpResult __LookUpResultData;
        public GetLookUpResult LookUpResultData {
            get { return __LookUpResultData; }
            set {
                Set(() => LookUpResultData, ref __LookUpResultData, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private Option __selectedType;
        public Option SelectedType {
            get { return this.__selectedType; }
            set {
                Set(() => SelectedType, ref __selectedType, value);
                if (LookUpResultData != null) { LookUpResultData.wType = value != null ? value.Key : string.Empty; }
            }
        }
        private string __typeName;
        public string TypeName {
            get { return __typeName; }
            set {
                Set(() => TypeName, ref __typeName, value);
            }
        }

        public CRMLookUpDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMLOOKUPDTL;
            ModuleTitle = "CRMLOOKUPDTL";
            TitleName = Lang.typeCRMLOOKUPDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsActive = true;
            _oldLookUpResult = new GetLookUpResult();
            LookUpResultData = new GetLookUpResult();
            LookUpResultData.wStatus = (char)Status.Active;
            _oldLookUpResult.wStatus = LookUpResultData.wStatus;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetLookUpResult _lookUpResult = ParamIn.bData as GetLookUpResult;
                _oldLookUpResult = (GetLookUpResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_lookUpResult != null) {
                    if (_lookUpResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    //LookUpResultData.RowID = _lookUpResult.RowID;
                    LookUpResultData.wType = _lookUpResult.wType;
                    LookUpResultData.wCode = _lookUpResult.wCode;
                    LookUpResultData.wParentCode = _lookUpResult.wParentCode;
                    LookUpResultData.wLangCd = _lookUpResult.wLangCd;
                    if (string.Equals(LookUpResultData.wLangCd, "zh-TW", StringComparison.OrdinalIgnoreCase)) {
                        LookUpResultData.wLangCd = "zh-TW";
                    } else if (string.Equals(LookUpResultData.wLangCd, "en-GB", StringComparison.OrdinalIgnoreCase)) {
                        LookUpResultData.wLangCd = "en-GB";
                    }
                    LookUpResultData.wTitle = _lookUpResult.wTitle;
                    LookUpResultData.wDescr = _lookUpResult.wDescr;
                    LookUpResultData.wCanEdit = _lookUpResult.wCanEdit;
                    LookUpResultData.wCanSelect = _lookUpResult.wCanSelect;
                    LookUpResultData.wStatus = _lookUpResult.wStatus;
                    LookUpResultData.wSeqNo = _lookUpResult.wSeqNo;
                    SequenceNo = _lookUpResult.wSeqNo;
                    IsCanEdit = _lookUpResult.wCanEdit.Equals('Y');
                    IsCanSelect = _lookUpResult.wCanSelect.Equals('Y');
                    IsEnable = false;
                    UcUpdatedbyVM.wUpdByCName = _lookUpResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _lookUpResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _lookUpResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _lookUpResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsEnable = true;
                ObservableCollection<GetLookUpResult> record = ParamIn.bData as ObservableCollection<GetLookUpResult>;
                if (record != null && record.Count > 0) {
                    LookUpResultData.wSeqNo = ((short)Convert.ToInt32(record.Max(obj => obj.wSeqNo) + 1));
                    SequenceNo = ((short)Convert.ToInt32(record.Max(obj => obj.wSeqNo) + 1));

                } else {
                    LookUpResultData.wSeqNo = 1;
                    SequenceNo = 1;
                }
                _oldLookUpResult.wCanEdit = 'N';
                _oldLookUpResult.wCanSelect = 'N';
                _oldLookUpResult.wSeqNo = LookUpResultData.wSeqNo;
                //LoadData();
                UcUpdatedbyVM.IsShow = false;
                base.Preload();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(LookUpResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(LookUpResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            LoadData();
            base.Preload();
        }

        #region ResetCommand
        public override void Run_ResetCommand() {
            LookUpResultData = new GetLookUpResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //種類
            if (SelectedType == null) {
                if (!string.IsNullOrWhiteSpace(TypeName) && WTypeLst != null && WTypeLst.Count > 0) {
                    if (WTypeLst.Where(obj => obj.Title == TypeName).ToList().Count == 0) {
                        TypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wType)));
                        return false;
                    } else {
                        SelectedType = WTypeLst.Where(dl => dl.Title == TypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TypeName) && (WTypeLst == null || WTypeLst.Count == 0)) {
                    TypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wType)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(LookUpResultData.wType) || LookUpResultData.wType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.msgTypeError)));
                return false;
            } else if (string.IsNullOrEmpty(LookUpResultData.wCode) || LookUpResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(LookUpResultData.wLangCd) || LookUpResultData.wLangCd.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wLangCd)));
                return false;
            } else if (string.IsNullOrEmpty(LookUpResultData.wTitle) || LookUpResultData.wTitle.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wTitle)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wSeqNo)));
                return false;
            } else if (LookUpResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCRMLookUp, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                if (LookUpResultData.wDescr == null)
                    LookUpResultData.wDescr = "";
                if (LookUpResultData.wParentCode == null)
                    LookUpResultData.wParentCode = "";

                List<SetLookUpResult> list = new List<SetLookUpResult>();
                list.Add(
                     new SetLookUpResult {
                         wType = LookUpResultData.wType,
                         wCode = LookUpResultData.wCode,
                         wParentCode = LookUpResultData.wParentCode,
                         wLangCd = LookUpResultData.wLangCd,
                         wTitle = LookUpResultData.wTitle,
                         wDescr = LookUpResultData.wDescr,
                         wSeqNo = ((short)Convert.ToInt32(SequenceNo)),
                         wStatus = LookUpResultData.wStatus,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                         wCanEdit = (IsCanEdit) ? 'Y' : 'N',
                         wCanSelect = (IsCanSelect) ? 'Y' : 'N',
                     });

                SetLookUpRt rt = new SetLookUpRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetLookUpRp _setLookUpRp = _repository.SetLookUp(rt, ParamIn.bActionType);
                if (_setLookUpRp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LookUp Counter ", ParamIn.bActionType.ToString(), Lang.global_msgRecordExist));
                } else
                    Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LookUp Counter ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareLookUpDtl();
            }

            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetLookUpResult result = _oldLookUpResult;
                List<SetLookUpResult> list = new List<SetLookUpResult>();
                list.Add(
                    new SetLookUpResult {
                        //RowID = result.RowID,
                        wCode = result.wCode,
                        wParentCode = result.wParentCode,
                        wLangCd = result.wLangCd,
                        wTitle = result.wTitle,
                        wDescr = result.wDescr,
                        wType = result.wType,
                        wSeqNo = result.wSeqNo,
                        wStatus = 'A',
                        wCanEdit = result.wCanEdit,
                        wCanSelect = result.wCanSelect,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetLookUpRt rt = new SetLookUpRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetLookUp(rt, ActionType.DELETE);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Lookup Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion

        private bool CompareLookUpDtl() {
            char wCanEdit = IsCanEdit == true ? 'Y' : 'N';
            char wCanSelect = IsCanSelect == true ? 'Y' : 'N';
            if (wCanEdit != _oldLookUpResult.wCanEdit)
                return true;
            else if (wCanSelect != _oldLookUpResult.wCanSelect)
                return true;
            else if (LookUpResultData.wCode != _oldLookUpResult.wCode)
                return true;
            else if (LookUpResultData.wDescr != _oldLookUpResult.wDescr)
                return true;
            else if (SequenceNo != _oldLookUpResult.wSeqNo)
                return true;
            else if (LookUpResultData.wStatus != _oldLookUpResult.wStatus)
                return true;
            else if (LookUpResultData.wTitle != _oldLookUpResult.wTitle)
                return true;
            else if (LookUpResultData.wParentCode != _oldLookUpResult.wParentCode)
                return true;
            else if (!string.Equals(LookUpResultData.wLangCd, _oldLookUpResult.wLangCd, StringComparison.OrdinalIgnoreCase))
                return true;
            else if (LookUpResultData.wType != _oldLookUpResult.wType)
                return true;

            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> wTypeList = new ObservableCollection<Option>();
                GetLookupTypeRp _u = _repository.GetLookupType();
                wTypeList.Add(new Option { Title = string.Empty, Key = "" });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetLookupTypeResult result in _u.wLst)
                        wTypeList.Add(new Option { Title = result.wType, Key = result.wType.ToString() });
                }
                WTypeLst = wTypeList;
                if (WTypeLst != null && WTypeLst.Count > 0 && LookUpResultData.wType != null) {
                    SelectedType = WTypeLst.Where(obj => obj.Key == LookUpResultData.wType).FirstOrDefault();
                }

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = statusList;

                LanguageLst = new ObservableCollection<Option>();
                LanguageLst.Add(new Option { Title = "zh-TW", Key = "zh-TW" });
                LanguageLst.Add(new Option { Title = "en-GB", Key = "en-GB" });

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


    }

}
