using GalaSoft.MvvmLight.Command;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class ShiftUserLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftUserLstViewModel>(TypeKey);
        }

        private PlaceRepository __repository = new PlaceRepository();
        private int? __compNo;
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PLACE_FOLLOWSTAFF;
            ModuleTitle = "";

            base.Set_ViewModel();
        }
        public override void Preload() {
            base.Preload();

            if (ParamIn.bData != null) {
                __compNo = ParamIn.bData as int?;
            }
            if (ParamIn.bActionType == ActionType.INSERT)
                IsEnableSelect = true;
            else
                IsEnableSelect = false;
            LoadData();
        }

        private ObservableCollection<GetAllShiftUser_PlaceResult> __allShiftUser_PlaceResult;
        public ObservableCollection<GetAllShiftUser_PlaceResult> AllShiftUser_PlaceResult { get { return __allShiftUser_PlaceResult; } set { Set(() => AllShiftUser_PlaceResult, ref __allShiftUser_PlaceResult, value); } }

        private char __capitalType;
        public char capitalType {
            get { return __capitalType; }
            set {
                Set(() => capitalType, ref __capitalType, value);
            }
        }

        private bool __isEnableSelect = false;
        public bool IsEnableSelect {
            get { return __isEnableSelect; }
            set {
                Set(() => IsEnableSelect, ref __isEnableSelect, value);
            }
        }

        //Command Function
        //Just override the command which you use.

        //Grid Command
        private ICommand __selectGrid;
        public ICommand selectGrid {
            get {
                if (__selectGrid == null) {
                    __selectGrid = new RelayCommand<GetAllShiftUser_PlaceResult>((param) => SelectData(param));
                }
                return __selectGrid;
            }
        }

        public override void Run_SearchCommand() {
            LoadData();
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetAllShiftUser_PlaceRt _rt = new GetAllShiftUser_PlaceRt();
                _rt.pCompNo = __compNo ?? 0;
                _rt.pDeptCode = "FRONT";
                //_rt.pDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8).Date;
                _rt.pDate = DateTime.UtcNow.AddHours(8).Date;
                _rt.pShift = LoginInfo.wInputShift.First();
                _rt.pSetDateTime = DateTime.UtcNow.AddHours(8);
                GetAllShiftUser_PlaceRp _u = await __repository.GetAllShiftUser_Place(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        AllShiftUser_PlaceResult = new ObservableCollection<GetAllShiftUser_PlaceResult>(_u.wLst);
                    } else {
                        if (AllShiftUser_PlaceResult != null)
                            AllShiftUser_PlaceResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SelectData(GetAllShiftUser_PlaceResult pRecord) {
            if (AllShiftUser_PlaceResult.Where(s => s.wStatus != 'O').Count() > 0) {
                ShowMessage(DialogType.Error, Lang.typePLACE_FOLLOWSTAFF_Core + Lang.txtError);
            } else if (!IsEnableSelect) {
                ShowMessage(DialogType.Information, Lang.global_txtHasPeddingFollowStaff);
            } else {
                ParamOut = new Model.ShiftUserModel() { ShiftUserData = pRecord };
                PopupClose(true);
            }
        }
        #endregion
    }
}