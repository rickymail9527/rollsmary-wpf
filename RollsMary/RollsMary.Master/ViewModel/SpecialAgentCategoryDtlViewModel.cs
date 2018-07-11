using GalaSoft.MvvmLight.Command;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class SpecialAgentCategoryDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                //_UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialAgentCategoryDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion

        #region Constructor
        public SpecialAgentCategoryDtlViewModel(IMasterRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        public ICommand _AddAgentAcc;
        public ICommand AddAgentAcc {
            get {
                if (_AddAgentAcc == null) {
                    _AddAgentAcc = new RelayCommand(() => this.OnAddAgentAccCommand(), () => true);
                }
                return _AddAgentAcc;
            }
        }

        private ICommand _DelGrid;
        public ICommand DelGrid {
            get {
                if (_DelGrid == null) {
                    _DelGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _DelGrid;
            }
        }

        private string _AgentCategoryType;
        public string AgentCategoryType {
            get { return _AgentCategoryType; }
            set {
                Set(() => AgentCategoryType, ref _AgentCategoryType, value);
                AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>();

            }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set {
                Set(() => wRemark, ref _wRemark, value);
            }
        }

        private ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> _AgentCategoryLstResult;
        public ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> AgentCategoryLstResult {
            get { return _AgentCategoryLstResult; }
            set { Set(() => AgentCategoryLstResult, ref _AgentCategoryLstResult, value); }
        }

        private ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> _CurAgentCategoryLstResult;
        public ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> CurAgentCategoryLstResult {
            get { return _CurAgentCategoryLstResult; }
            set { Set(() => CurAgentCategoryLstResult, ref _CurAgentCategoryLstResult, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPECIALAGENTCATEGORYDTL;
            SetDtlTitleName(Lang.typeSPECIALAGENTCATEGORYDTL_Core);

            AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>();
            AgentCategoryType = "SPECIAL_OPERATE_BPLAY_ACC";

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (!AgentCategoryLstResult.Any()) {
                ShowMessage(DialogType.Caution, Lang.txtMsgNoRecord);
                return false;
            }
            foreach (var item in AgentCategoryLstResult) {
                if (CurAgentCategoryLstResult != null && CurAgentCategoryLstResult.Where(w => w.wType == item.wType && w.wYearMth == item.wYearMth && w.wValue == item.wValue).Any()) {
                    ShowMessage(DialogType.Caution, Lang.global_msgRecordExist + " : " + item.wValue_Display);
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }


        #endregion

        #region private Function
        private async void SaveData() {
            foreach (var item in AgentCategoryLstResult) {
                item.wUpdBy = base.UpdateUserRid ?? 0;
            }
            SetBaseRp _rtn = await _repository.SetAgentCategory(AgentCategoryLstResult.Select(s => s.CastWithPropertyNames<GetAgentCategoryLstResult>()).ToList(), 'I');
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                ProcessSMS(AgentCategoryLstResult, 'I');
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void OnAddAgentAccCommand() {
            if (AgentCategoryType == "SPECIAL_OPERATE_BPLAY_ACC") {
                if (UcAgentCodeVM.AgentData == null) {
                    ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
                } else {
                    if (AgentCategoryLstResult != null && AgentCategoryLstResult.Where(w => w.wValue == UcAgentCodeVM.wAgentCodeIn).Any()) {
                        ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
                    } else {
                        AgentCategoryLstResult.Add(new GetAgentCategoryLst_ByAgentCodeInResult { wType = AgentCategoryType, wValue = UcAgentCodeVM.wAgentCodeIn, wValue_Display = UcAgentCodeVM.wAgentCode_DisPlay, wValue_CName = UcAgentCodeVM.wAgentCName, wYearMth = "", wRemark = wRemark ?? "" });
                        RaisePropertyChanged("AgentCategoryLstResult");
                    }
                }
            }
        }

        private void DelData(object pRecord) {
            AgentCategoryLstResult.Remove((GetAgentCategoryLst_ByAgentCodeInResult)pRecord);
            RaisePropertyChanged("AgentCategoryLstResult");
        }

        private async void LoadData() {
            try {
                GetAgentCategoryLst_ByAgentCodeInRt _rt = new GetAgentCategoryLst_ByAgentCodeInRt();
                _rt.pType = "SPECIAL_OPERATE_BPLAY_ACC";
                _rt.pAgentCodeIn = "";
                _rt.bPageNum = 1;
                _rt.bPageSize = 999999;
                GetAgentCategoryLst_ByAgentCodeInRp _c = await _repository.GetAgentCategoryLst_ByAgentCodeInAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        CurAgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>(_c.wLst);
                    }
                }
            } catch (System.Exception) {
                throw;
            }
        }

        private void ProcessSMS(ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> pAgentCagegoryLstData, char pActionType) {
            try {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();

                _smsModel.SMSType = SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                _smsModel.pSMSSpecialAgentCategoryModel = new Share.Models.SMS.SMSSpecialAgentCategoryModel();
                _smsModel.pSMSSpecialAgentCategoryModel.wActionType = pActionType;
                _smsModel.pSMSSpecialAgentCategoryModel.wUpdDtStr = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);
                if (pAgentCagegoryLstData != null && pAgentCagegoryLstData.Count > 0) {
                    List<string> _agentList = new List<string>();
                    pAgentCagegoryLstData.ToList().ForEach(s => _agentList.Add(string.Format("{0} {1}(rollsmary://{2})", s.wValue_Display, s.wValue_CName, s.wValue)));
                    _smsModel.pSMSSpecialAgentCategoryModel.wAgentListStr = string.Join(",\r\n", _agentList.ToArray());
                }

                smsModelList.Add(_smsModel);

                BaseSetSMS(smsModelList);
            } finally {

            }
        }
        #endregion
    }
}
