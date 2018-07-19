using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class SpecialSMSWorkLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialSMSWorkLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        #region Constructor
        public SpecialSMSWorkLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;

        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Date, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowDate = true, pDate_DateText = Lang.wDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SpecialSMSStatus.OptionsAll, pUcList_ItemListName = Lang.txtSMSStatus });
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetSpecialSMSWorkLstResult> _SpecialSMSWorkLstResult;
        public ObservableCollection<GetSpecialSMSWorkLstResult> SpecialSMSWorkLstResult { get { return _SpecialSMSWorkLstResult; } set { Set(() => SpecialSMSWorkLstResult, ref _SpecialSMSWorkLstResult, value); } }

        public List<long> wSelectedSetRowID { get; set; }
        public string wSetRowIDs { get; set; }

        private bool _IsEnableGENSMS = false;

        public bool IsEnableGENSMS {
            get { return _IsEnableGENSMS; }
            set { Set(() => IsEnableGENSMS, ref _IsEnableGENSMS, value); }
        }
        #endregion

        #region Command
        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand __CheckAllCommand;
        public ICommand CheckAllCommand {
            get {
                if (__CheckAllCommand == null) {
                    __CheckAllCommand = new RelayCommand(() => OnCheckAllCommand());
                }
                return __CheckAllCommand;
            }
        }

        private ICommand __UncheckAllCommand;
        public ICommand UncheckAllCommand {
            get {
                if (__UncheckAllCommand == null) {
                    __UncheckAllCommand = new RelayCommand(() => OnUncheckAllCommand());
                }
                return __UncheckAllCommand;
            }
        }

        private ICommand __GenerateSMSCommand;
        public ICommand GenerateSMSCommand {
            get {
                if (__GenerateSMSCommand == null) {
                    __GenerateSMSCommand = new RelayCommand(() => OnGenerateSMSCommand());
                }
                return __GenerateSMSCommand;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPECIALSMSWORKLST;
            TitleName = Lang.typeSPECIALSMSWORKLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }
        public override void Preload() {
            IsEnableGENSMS = Check_RoleFunction("GENSMS", FunctionCd);

            wSelectedSetRowID = new List<long>();

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            wSelectedSetRowID = new List<long>();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_SMSCommand() {
            SendSMS();
            base.Run_SMSCommand();
        }
        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetDeviceListResult>(pListView);
        //}
        #endregion

        #region private function
        private async void LoadData(bool isGen = false) {
            IsBusy = true;
            IsEnableGENSMS = false;
            try {
                GetSpecialSMSWorkLstRt _rt = new GetSpecialSMSWorkLstRt() {
                    pDate = _spvm.UcDateVM.wDate,
                    pStatus = _spvm.UcList1VM.Key,
                    pIsGen = isGen ? "Y" : "N",
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pUpdby = UpdateUserRid ?? 0,
                    pSetRowIDs = wSetRowIDs,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetSpecialSMSWorkLstRp _u = await _repository.GetSpecialSMSWorkLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        _u.wLst.ToList().ForEach(f => f.wEnableEdit = true); // for IsReadOnly = true, so Edit is disabled after Load
                        SpecialSMSWorkLstResult = new ObservableCollection<GetSpecialSMSWorkLstResult>(_u.wLst);
                        SpecialSMSWorkLstResult.Where(m => wSelectedSetRowID.Contains(m.SetRowID)).ToList().ForEach(f => f.wIsSelected = true);

                        _UcPagerVM.RecordCount = SpecialSMSWorkLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }

                        if (isGen) {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (SpecialSMSWorkLstResult != null)
                            SpecialSMSWorkLstResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
                IsEnableGENSMS = Check_RoleFunction("GENSMS", FunctionCd);
            }
        }

        private void OnCheckAllCommand() {
            foreach (var _item in SpecialSMSWorkLstResult) {
                _item.wIsSelected = true;
            }
        }

        private void OnUncheckAllCommand() {
            foreach (var _item in SpecialSMSWorkLstResult) {
                _item.wIsSelected = false;
            }
        }

        private void OnGenerateSMSCommand() {
            var _selected = SpecialSMSWorkLstResult.Where(m => m.wIsSelected);

            if (_selected.Any()) {
                if (_selected.Where(m => !string.IsNullOrEmpty(m.wMessage)).Any() &&
                    MessageBox.Show(Lang.txt_msgOverwriteExistingContent, "", MessageBoxButton.OKCancel, MessageBoxImage.Question) != MessageBoxResult.OK) {
                    return;
                }
            } else {
                ShowMessage(DialogType.Information, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.txtSMSSendType));
                return;
            }

            Check_ActionCodeProcess("GENSMS", new ModelBase() { bFunctionCd = FunctionCd });
        }

        private void EditData(object pRecord) {
            //Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT });
            var _r = pRecord as GetSpecialSMSWorkLstResult;
            _r.wEnableEdit = !_r.wEnableEdit;
        }
        private void GenerateSMS() {
            wSelectedSetRowID = SpecialSMSWorkLstResult.Where(m => m.wIsSelected).Select(s => s.SetRowID).ToList();

            if (wSelectedSetRowID.Count > 0) {
                wSetRowIDs = string.Join(",", wSelectedSetRowID);

                LoadData(true);
            }
        }

        private async Task<bool> SaveData(bool sendSMS = false) {
            SetSpecialSMSRt pRt = new SetSpecialSMSRt();
            List<SetSpecialSMSResult> tmpData = new List<SetSpecialSMSResult>();

            tmpData = SpecialSMSWorkLstResult.Where(m => m.wStatus == 'A').Select(s => s.CastWithPropertyNames<SetSpecialSMSResult>()).ToList();

            if (tmpData.Count > 0) {
                tmpData.Where(m => m.wStatus == 'A').ToList().ForEach(m => {
                    m.RecordState = "U";
                    m.wDate = _spvm.UcDateVM.wDate;
                    m.wAgentCodeIn = string.Empty;
                    m.wUpdBy = UpdateUserRid;
                    //m.wStatus = sendSMS ? 'S' : 'A';
                });

                pRt.pData = tmpData.ToArray();
                pRt.bMainCompNo = LoginInfo.wCompMainNo;
                SetSpecialSMSRp rp = await _repository.SetSpecialSMS(pRt);
                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    if (!sendSMS) {
                        Run_SearchCommand();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + rp.msg);

                    return false;
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            return true;
        }

        private async void SendSMS() {
            IsBusy = true;

            try {
                // Save Before Send
                var _saveRtn = await SaveData();

                if (!_saveRtn) return;

                string _sendGrp = string.Empty;
                string _smsStatus = string.Empty;
                string _smsStatusBase = string.Empty;
                string _smsMessage = string.Empty;
                long? _pUpdateUserRid = base.UpdateUserRid ?? 0;

                var _toSendGrpLst = SpecialSMSWorkLstResult.Where(m => m.wIsSelected && !string.IsNullOrWhiteSpace(m.wMessage) && m.RowID > 0).ToList();

                if (_toSendGrpLst.Count == 0) {
                    ShowMessage(DialogType.Information, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.txtSMSSendType));
                    return;
                }

                foreach (var _grp in _toSendGrpLst) {
                    _sendGrp = string.Empty;
                    _smsMessage = _grp.wMessage;
                    _smsStatusBase = _smsStatus = "Q";
                    List<Share.Models.SMS.eSMSExten> __eSMSLst = new List<Share.Models.SMS.eSMSExten>();
                    List<Share.Models.SMS.eSMSTelDtl> _agentTelList = new List<Share.Models.SMS.eSMSTelDtl>();
                    List<Share.Models.SMS.eSMSMessage> __smsMsgLst = new List<Share.Models.SMS.eSMSMessage>();

                    var _rp = new GetUsrSMSTel_BySMSGrpRp();

                    _rp = await _repository.GetUsrSMSTel_BySMSGrp(new GetUsrSMSTel_BySMSGrpRt { pSMSGrp = _grp.wSMSGrp, pType = _grp.wUserType });

                    if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                        foreach (var _telRecord in _rp.wLst) {
                            _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = _telRecord.wTel, wAgentCodeIn = string.Empty });
                        }
                    } else {
                        ShowMessage(DialogType.Warning, string.Format("{0}{1} ({2})", Lang.global_txtNotFound, Lang.global_txtTelNo, _grp.wDesc));
                        return;
                    }

                    _sendGrp += string.Join(",", _rp.wLst.Select(s => s.wTel).ToList()) + ";";

                    Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wDate = DateTime.UtcNow.AddHours(8),
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wMessage = _smsMessage,
                        wSendGrp = _sendGrp ?? "",
                        wRelatedAgentCodeIn = "",
                        wSendDateTime = DateTime.UtcNow.AddHours(8),
                        wShift = LoginInfo.wInputShift,
                        wType = SMSTemplateType.SMS_DAILY_ACCOUNT.ToString(),
                        wStatus = _smsStatusBase,
                        wRoomId = null,
                        wIsSentUpLvl = 'N',
                        wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                        wReferRid = _grp.RowID,
                        wActionDt = null,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wSendType = _grp.wUserType
                    };

                    List<Share.Models.SMS.eSMSTelDtl> _eSMSTelDtlLst = new List<Share.Models.SMS.eSMSTelDtl>();

                    Share.Models.SMS.eSMSMessage _msg = new Share.Models.SMS.eSMSMessage {
                        wLang = "HKG",
                        wRefRowID = __eSMSLst.Count,
                        wMessage = _smsMessage
                    };
                    __smsMsgLst.Add(_msg);

                    foreach (Share.Models.SMS.eSMSTelDtl _agentTel in _agentTelList) {
                        _agentTel.wLang = "HKG";
                        _eSMSTelDtlLst.Add(_agentTel);
                    }

                    __eSMSLst.Add(_data);

                    Share.Models.SMS.SetProcessSMSModel _rt = new Share.Models.SMS.SetProcessSMSModel() {
                        pDataSMS = __eSMSLst,
                        pDataSMSMsg = __smsMsgLst,
                        pDataSMSTelDtl = _eSMSTelDtlLst,
                        pMainCompNo = LoginInfo.wCompNo
                    };

                    string _u = string.Empty;
                    _u = await SendSMS(_rt);

                    if (_u == "OK") {
                        ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _u);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _ex.Message);

            } finally {
                LoadData();
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == FunctionCd) {
                switch (pActionType) {
                    case "GENSMS":
                        GenerateSMS();
                        break;
                }
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcDateVM.wDate = System.DateTime.UtcNow.Date;
        }
        #endregion
    }
}
