using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;


namespace RollsMary.Others.ViewModel {
    public class OtherJunketDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OtherJunketDtlViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository;
        #endregion

        #region Constructor
        public OtherJunketDtlViewModel(IOthersRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private GetJunket_ByRowIDResult _JunketResult;
        public GetJunket_ByRowIDResult JunketResult { get { return _JunketResult; } set { Set(() => JunketResult, ref _JunketResult, value); } }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OTHERJUNKETDTL;
            SetDtlTitleName(Lang.typeOTHERJUNKETDTL_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (JunketResult.wCompNo == 0 || string.IsNullOrEmpty(JunketResult.wJunketCode) || string.IsNullOrEmpty(JunketResult.wCName)
                || string.IsNullOrEmpty(JunketResult.wEName) || string.IsNullOrEmpty(JunketResult.wStatus.ToString())) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private functin
        private async void LoadData() {
            GetJunket_ByRowIDRp _u = await _repository.GetJunket_ByRowID((ParamIn == null) ? -1 : ParamIn.bRowID);
            if (_u.msg == "OK") {
                JunketResult = _u.wLst;
                //UcCompanyVM.wIsEnabled = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
            if (JunketResult == null) {
                JunketResult = new GetJunket_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wJunketCode = "",
                    wCName = "",
                    wEName = "",
                    wStatus = 'A'
                };
                //UcCompanyVM.wIsEnabled = true;
            }
            UcCompanyVM.wIsEnabled = false;//公司编号是一直不可用的
            UcCompanyVM.wCompNo = JunketResult.wCompNo;
        }
        private async void SaveData() {
            JunketResult.wUpdBy = base.UpdateUserRid ?? 0;
            JunketResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            JunketResult.wCompNo = UcCompanyVM.wCompNo;
            string _rtn = await _repository.SetJunket(new List<GetJunket_ByRowIDResult>() { JunketResult }, ((EditRemittanceTranMessage)ParamIn).pActionType);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }
        #endregion
    }
}
