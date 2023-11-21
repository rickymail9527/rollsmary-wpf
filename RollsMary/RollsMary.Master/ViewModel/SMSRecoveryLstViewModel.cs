using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class SMSRecoveryLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SMSRecoveryLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        #region Constructor
        public SMSRecoveryLstViewModel(IMasterRepository pRepository) {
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
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowTime = true,
                        pDatePeriod_IsShowDateShift = false,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    List<Option> options1 = SMSTypeLst.Options;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 2,
                        pUcList_ItemList = options1,
                        pUcList_ItemListName = Lang.global_txtSearchType,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 3,
                        pText_Text = Lang.wRowID,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.CheckBox1,
                        pVisibility = true,
                        pSeq = 4,
                        pCheckBox_Text = Lang.txtIsRecovered,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetSMSRecoveryResult> _SMSRecoveryLstResult;

        public ObservableCollection<GetSMSRecoveryResult> SMSRecoveryLstResult {
            get {
                return _SMSRecoveryLstResult;
            }
            set { Set(() => SMSRecoveryLstResult, ref _SMSRecoveryLstResult, value); }
        }

        public List<long> wSelectedSetRowID { get; set; }
        public string wSetRowIDs { get; set; }

        #endregion

        #region Command
        //Grid Command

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

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SMSRECOVERYLST;
            TitleName = Lang.typeSMSRECOVERYLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }
        public override void Preload() {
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
            LoadData();
            base.Run_SearchCommand();
        }

        public override bool Before_SMSCommand() {
            if (SMSRecoveryLstResult == null || SMSRecoveryLstResult?.Where(m => m.wIsSelected).Any() == false) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoPlsChoose + "SMS");
                return false;
            }

            return base.Before_SMSCommand();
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
        private async void LoadData() {
            IsBusy = true;
            try {
                ReferRidModel[] ridLst = string.IsNullOrWhiteSpace(_spvm.wText1) ? new ReferRidModel[] { } : _spvm.wText1.Split(',').ToList().Select(s => new ReferRidModel { wReferRid = long.Parse(s) }).ToArray();

                GetSMSRecoveryRt _rt = new GetSMSRecoveryRt() {
                    pReferRidLst = ridLst,
                    pType = _spvm.UcList1VM.SelectedItem == null ? "" : _spvm.UcList1VM.SelectedItem.Key,
                    pFmDateTime = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDateTime = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pIsRecovered = _spvm.wCheckBox1[0]
                };
                GetSMSRecoveryRp _u = await _repository.GetSMSRecovery(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wLst.Count() > 0) {
                        SMSRecoveryLstResult = new ObservableCollection<GetSMSRecoveryResult>(_u.wLst);

                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (SMSRecoveryLstResult != null)
                            SMSRecoveryLstResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnCheckAllCommand() {
            foreach (var _item in SMSRecoveryLstResult) {
                _item.wIsSelected = true;
            }
        }

        private void OnUncheckAllCommand() {
            foreach (var _item in SMSRecoveryLstResult) {
                _item.wIsSelected = false;
            }
        }

        private async void SendSMS() {
            IsBusy = true;
            List<SMSRecoveryModel> recModelLst = new List<SMSRecoveryModel>();

            try {
                await Task.Run(() => {
                    SMSRecoveryLstResult.Where(m => m.wIsSelected).ToList().ForEach(e => recModelLst.Add(e.CastWithPropertyNames<SMSRecoveryModel>()));

                    foreach (var recModel in recModelLst) {
                        List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                        SetSMSModel reSendModel = new SetSMSModel {
                            SMSType = recModel.wType,
                            pSMSRecoveryModel = recModel
                        };

                        smsModelList.Add(reSendModel);

                        BaseSetSMS(smsModelList);
                    }
                });

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _ex.Message);

            } finally {
                LoadData();
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }

        private void SetInitSearchPanel() {
            _spvm.UcList1VM.SelectedItem = null;
            _spvm.wCheckBox1 = "N";
            _spvm.wText1 = "";
            _spvm.UcDateTimePeriodVM.wDateShift = "";
            _spvm.UcDateTimePeriodVM.wFmDate = DateTime.UtcNow.AddHours(8).AddDays(-3).Date;
            _spvm.UcDateTimePeriodVM.wToDate = DateTime.UtcNow.AddHours(8).AddDays(1).Date;
        }
        #endregion
    }
}
