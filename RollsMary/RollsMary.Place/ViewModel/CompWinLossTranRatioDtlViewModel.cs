using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Place.ViewModel {
    public class CompWinLossTranRatioDtlViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompWinLossTranRatioDtlViewModel>(TypeKey);
        }

        private PlaceRepository _repository = new PlaceRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPWINLOSSRATIODTL;
            SetDtlTitleName(Lang.txtCompWinLossTranRatioLst);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            wType = "LOCATIONGRP";
            LoadData();
            base.Preload();
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMthText = Lang.wYearMth;
                    //_UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                    //_UcDateVM.HasAllYearMthLst = true;
                }
                return _UcDateVM;
            }
        }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = false;
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowCage = false;
                    //_UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                }
                return _UcCompanyVM;
            }
        }


        private GetCompWinLossTranRatioResult _CompWinLossTranRatioResult = new GetCompWinLossTranRatioResult();
        public GetCompWinLossTranRatioResult CompWinLossTranRatioResult {
            get { return _CompWinLossTranRatioResult; }
            set {
                Set(() => CompWinLossTranRatioResult, ref _CompWinLossTranRatioResult, value);
                //_DepartmentResult.wUserLineGrp = LoginInfo.wLineGrp;
            }
        }

        private string _wType;

        public string wType {
            get { return _wType; }
            set {
                Set(() => wType, ref _wType, value);

                if (_wType == "LOCATIONGRP") {
                    UcCompanyVM.wLocation = "";
                    UcCompanyVM.wCompNo = 0;
                    UcCompanyVM.IsShowLocation = true;
                    UcCompanyVM.IsShowComp = false;
                    UcCompanyVM.IsShowAllCompany = UcCompanyVM.IsShowCage = false;
                } else {
                    UcCompanyVM.wLocation = "";
                    UcCompanyVM.wCompNo = 0;
                    UcCompanyVM.IsShowLocation = false;
                    UcCompanyVM.IsShowComp = true;
                    UcCompanyVM.IsShowAllCompany = UcCompanyVM.IsShowCage = false;
                }
            }
        }

        public override bool Before_SaveCommand() {
            var _wCode = wType == "LOCATIONGRP" ? UcCompanyVM.wLocation : UcCompanyVM.wCompNo.ToString();

            return DoValidation(new Dictionary<string, bool>() {
                { Lang.global_msgMissData, string.IsNullOrWhiteSpace(_wCode) || _wCode == "0" },
                { Lang.global_msgErrCannotBeNegativeOrZero, CompWinLossTranRatioResult.wRatio <= 0 }
            });
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            SaveData('D');
            base.Run_DelCommand();
        }

        #region Function
        private void LoadData() {
            CompWinLossTranRatioResult = (GetCompWinLossTranRatioResult)(ParamIn.bData);

            if (ParamIn.bActionType == ActionType.EDIT) {
                wType = CompWinLossTranRatioResult.wType;

                if (wType == "LOCATIONGRP") {
                    UcCompanyVM.wLocation = CompWinLossTranRatioResult.wCode;
                } else {
                    UcCompanyVM.wCompNo = int.Parse(CompWinLossTranRatioResult.wCode);
                }

                UcDateVM.wYearMth = CompWinLossTranRatioResult.wYearMth;
            }
        }

        private async void SaveData(char? actionType = null) {
            IsBusy = true;

            try {
                CompWinLossTranRatioResult.wType = wType;
                CompWinLossTranRatioResult.wCode = wType == "LOCATIONGRP" ? UcCompanyVM.wLocation : UcCompanyVM.wCompNo.ToString();
                CompWinLossTranRatioResult.wYearMth = UcDateVM.wYearMth;
                CompWinLossTranRatioResult.wStatus = 'A';
                CompWinLossTranRatioResult.wUpdBy = base.UpdateUserRid ?? 0;
                CompWinLossTranRatioResult.wUpdDt = DateTime.UtcNow.AddHours(8);

                var _list = new List<GetCompWinLossTranRatioResult>();
                _list.Add(CompWinLossTranRatioResult);

                var rt = new SetCompWinLossTranRatioRt() {
                    pData = _list.ToArray(),
                    bActionType = actionType == null ? ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U' : actionType,
                    bMainCompNo = LoginInfo.wCompMainNo
                };

                string _rtn = await _repository.SetCompWinLossTranRatioAsync(rt);
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        private void _UcDateVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {

        }

        private void _UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {

        }
    }
}