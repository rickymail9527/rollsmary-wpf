using GalaSoft.MvvmLight.Command;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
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
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class PlaceNotifyApprovalViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceNotifyApprovalViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PLACE_NOTIFYAPPROVAL;
            //ModuleTitle = Lang.typePLACE_NOTIFYAPPROVAL_Core;
            //TitleName = Lang.typePLACE_NOTIFYAPPROVAL_Core;
            base.Set_ViewModel();
        }

        #region Constructor
        public PlaceNotifyApprovalViewModel(IPlaceRepository repository) {
            __repository = repository;
        }
        #endregion
        #region properties
        private ObservableCollection<GetPlaceNotifyTranLstResult> __PlaceNotifyTranLstResult;
        public ObservableCollection<GetPlaceNotifyTranLstResult> PlaceNotifyTranLstResult {
            get { return __PlaceNotifyTranLstResult; }
            set { Set(() => PlaceNotifyTranLstResult, ref __PlaceNotifyTranLstResult, value); }
        }

        public int CompNo { get; set; }

        private string __HideColumns;
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion

        #region Command
        //Grid Command
        private ICommand _ApproveGrid;
        public ICommand ApproveGrid {
            get {
                if (_ApproveGrid == null) {
                    _ApproveGrid = new RelayCommand<object>((param) => ApproveData(param));
                }
                return _ApproveGrid;
            }
        }

        private ICommand _OnSiteContactGrid;
        public ICommand OnSiteContactGrid {
            get {
                if (_OnSiteContactGrid == null) {
                    _OnSiteContactGrid = new RelayCommand<object>((param) => OnSiteContactData(param));
                }
                return _OnSiteContactGrid;
            }
        }

        private ICommand _FollowContactGrid;
        public ICommand FollowContactGrid {
            get {
                if (_FollowContactGrid == null) {
                    _FollowContactGrid = new RelayCommand<object>((param) => FollowContactData(param));
                }
                return _FollowContactGrid;
            }
        }
        #endregion

        #region public functions
        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is int) {
                CompNo = (int)ParamIn.bData;
            }
            LoadData();
            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.PLACE_MDCONTACTNOTES) {
                if (pRtnType == PopupResultType.Success) {
                    LoadData();
                }

            }
        }

        #endregion

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                await Task.Run(() => HideColumnSetting());
                if (LoginInfo.wIsPlaceNotifyTranMD) {
                    LoadPlaceNotifyTranMDLst();
                } else {
                    LoadPlaceNotifyTranLst();
                }



            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPlaceNotifyTranLst() {

            GetPlaceNotifyTranLstRt _rt = new GetPlaceNotifyTranLstRt();
            _rt.pCompNo = CompNo;
            GetPlaceNotifyTranLstRp _a = await __repository.GetPlaceNotifyTranLst(_rt);
            if (_a.msg == "OK") {
                if (_a.wRecordCount > 0) {
                    PlaceNotifyTranLstResult = new ObservableCollection<GetPlaceNotifyTranLstResult>(_a.wLst);
                } else {
                    if (PlaceNotifyTranLstResult != null) {
                        PlaceNotifyTranLstResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
            }

        }

        private async void LoadPlaceNotifyTranMDLst() {

            GetPlaceNotifyTranLstRt _rt = new GetPlaceNotifyTranLstRt();
            _rt.pCompNo = CompNo;
            GetPlaceNotifyTranMDLstRp _a = await __repository.GetPlaceNotifyTranMDLst(_rt);
            if (_a.msg == "OK") {
                if (_a.wRecordCount > 0) {
                    List<GetPlaceNotifyTranLstResult> _getPlaceNotifyTranMDLst = _a.wLst.ToList().Select(s => s.CastWithPropertyNames<GetPlaceNotifyTranLstResult>()).ToList();
                    PlaceNotifyTranLstResult = new ObservableCollection<GetPlaceNotifyTranLstResult>(_getPlaceNotifyTranMDLst);
                } else {
                    if (PlaceNotifyTranLstResult != null) {
                        PlaceNotifyTranLstResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
            }

        }

        private void ApproveData(object pRecord) {
            var obj = (GetPlaceNotifyTranLstResult)pRecord;
            Check_ActionCodeProcess("APPROVEDATA", new ModelBase() {//APPROVE衝突了，換一個wActionType
                bData = obj,
                bActionType = ActionType.EDIT
            });
        }

        private void OnSiteContactData(object pRecord) {
            try {
                var obj = (GetPlaceNotifyTranLstResult)pRecord;
                MDContactNotesModel _model = new MDContactNotesModel() {
                    RowID = obj.RowID,
                    pAgentCodeIn = obj.wAgentCodeIn,
                    pLocationGrp = SysInfo.UcCompany.Where(s => s.wCompNo == obj.wCompNo).Select(s => s.wLocationGrp).FirstOrDefault(),
                    pLineGrp = LoginInfo.wLineGrp,
                    pStatus = 'O'
                };
                CreatePopup(typeof(MDContactNotesView).Module.Name, typeof(MDContactNotesView).FullName, "ONSITECONTACT", new ModelBase() { bRowID = obj.RowID, bData = _model, bFunctionCd = "ONSITECONTACT" }, true, ActionType.EDIT);
            } catch (Exception) {
            }
        }

        private void FollowContactData(object pRecord) {
            try {
                var obj = (GetPlaceNotifyTranLstResult)pRecord;
                MDContactNotesModel _model = new MDContactNotesModel() {
                    RowID = obj.RowID,
                    pAgentCodeIn = obj.wAgentCodeIn,
                    pLocationGrp = SysInfo.UcCompany.Where(s => s.wCompNo == obj.wCompNo).Select(s => s.wLocationGrp).FirstOrDefault(),
                    pLineGrp = LoginInfo.wLineGrp,
                    pStatus = 'O'
                };
                CreatePopup(typeof(MDContactNotesView).Module.Name, typeof(MDContactNotesView).FullName, "FOLLOWCONTACT", new ModelBase() { bRowID = obj.RowID, bData = _model, bFunctionCd = "FOLLOWCONTACT" }, true, ActionType.EDIT);
            } catch (Exception) {
            }
        }

        private void HideColumnSetting() {
            /*
                    0:現金確認 ;
                    1:MD駐場接觸;
                    2:MD原跟進接觸;
                    5:AP類型;
                    6:現金(萬);
                    7:開工本金(萬);
                    9:經手人;
                    10:MD跟進人
            */

            if (LoginInfo.wIsPlaceNotifyTranMD) {
                HideColumns = "0,6,9";

            } else {
                HideColumns = "1,2,5,7,10";
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Save
            //CreatePageAgentRoveDtl(pParam);
            if (pParam != null && pParam.bData is GetPlaceNotifyTranLstResult) {
                SetData(pParam.bData as GetPlaceNotifyTranLstResult);
            }
        }

        private async void SetData(GetPlaceNotifyTranLstResult pData) {
            if (pData != null) {
                SetPlaceNotifyTranRt _rt = new SetPlaceNotifyTranRt();
                _rt.pData = pData;
                _rt.bActionType = 'U';
                _rt.pData.wConfirmBy = base.UpdateUserRid ?? 0;
                _rt.pData.wConfirmDt = DateTime.UtcNow.AddHours(8);
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetPlaceNotifyTranRp _rtn = await __repository.SetPlaceNotifyTran(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            }
        }
        #endregion
    }
}
