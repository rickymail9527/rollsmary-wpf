using GalaSoft.MvvmLight.Command;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Foreign.ViewModel.Popup {
    public class ForeignSettleV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignSettleV2ViewModel>(TypeKey);
        }


        private IForeignRepository __repository;

        public ForeignSettleV2ViewModel(IForeignRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNSETTLEV2;

            ModuleTitle = Lang.txtForeignSettle;
            TitleName = Lang.txtForeignSettle;

            base.Set_ViewModel();
        }

        private string __DeleteSettle = "N";
        public string DeleteSettle {
            get { return __DeleteSettle; }
            set {
                if (__DeleteSettle != value) {
                    Set(() => DeleteSettle, ref __DeleteSettle, value);
                }
            }
        }

        private Visibility __IsDeleteVis = Visibility.Collapsed;
        public Visibility IsDeleteVis {
            get { return __IsDeleteVis; }
            set {
                if (__IsDeleteVis != value) {
                    Set(() => IsDeleteVis, ref __IsDeleteVis, value);
                }
            }
        }

        private bool _isSubmitSettle = true;
        public bool IsSubmitSettle {
            get { return _isSubmitSettle; }
            set {
                if (_isSubmitSettle != value) {
                    Set(() => IsSubmitSettle, ref _isSubmitSettle, value);
                }
            }
        }

        private bool _isEnabledPreview = true;
        public bool IsEnabledPreview {
            get { return _isEnabledPreview; }
            set {
                if (_isSubmitSettle != value) {
                    Set(() => IsEnabledPreview, ref _isEnabledPreview, value);
                }
            }
        }

        public override void Preload() {
            Load_Settle_Data();
            CheckSettleDone();

            if (((SetForeignSettleV2Rt)ParamIn.bRt).pIsAdminMode) {
                IsDeleteVis = Visibility.Visible;
                IsSubmitSettle = true;
            }

            base.Preload();
        }

        #region Command
        protected RelayCommand<object> __SubmitCommand;
        public RelayCommand<object> SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand<object>((param) => Check_Settle(param))
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        protected RelayCommand<object> __PreviewCommand;
        public RelayCommand<object> PreviewCommand {
            get {
                return __PreviewCommand ??
                       (__PreviewCommand = new RelayCommand<object>((param) => PreviewSettle(param))
                       );
            }
        }

        private decimal __wAgentComm;

        public decimal wAgentComm {
            get { return __wAgentComm; }
            set { Set(() => wAgentComm, ref __wAgentComm, value); }
        }

        private decimal __wAgentSalary;
        public decimal wAgentSalary {
            get { return __wAgentSalary; }
            set { Set(() => wAgentSalary, ref __wAgentSalary, value); }
        }

        private ObservableCollection<Model.ForeignSettleModel> __ForeignSettleData;
        public ObservableCollection<Model.ForeignSettleModel> ForeignSettleData {
            get { return __ForeignSettleData; }
            set { Set(() => ForeignSettleData, ref __ForeignSettleData, value); }
        }
        #endregion

        #region Function

        private void Check_Settle(object pSettleDate) {
            if (pSettleDate != null) {
                ((SetForeignSettleV2Rt)ParamIn.bRt).pSettleDate = (DateTime)pSettleDate;
            }

            if (DeleteSettle == "Y") {
                ((SetForeignSettleV2Rt)ParamIn.bRt).pIsDelete = "Y";
            }

            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.FOREIGNSETTLEV2);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            ((SetForeignSettleV2Rt)pParam.bRt).pUpdBy = UpdateUserRid ?? 0;

            switch (pFunctionCd) {
                case ViewModelCode.FOREIGNSETTLEV2:
                    SetForeignSettleV2Rp _u = __repository.SetForeignSettleV2((SetForeignSettleV2Rt)pParam.bRt);
                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                    }
                    break;
            }
        }

        private async void PreviewSettle(object pSettleDate) {
            try {
                IsBusy = true;

                if (pSettleDate != null) {
                    ((SetForeignSettleV2Rt)ParamIn.bRt).pSettleDate = (DateTime)pSettleDate;
                }
                ((SetForeignSettleV2Rt)ParamIn.bRt).pIsPreview = "Y";

                SetForeignSettleV2Rp _u = await __repository.SetForeignSettleV2Async((SetForeignSettleV2Rt)ParamIn.bRt);
                if (_u.ErrCode == 0) {
                    IsSubmitSettle = true;
                    Load_Settle_Data();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_Settle_Data() {
            GetForeignTranSettleV2Rp _u = await __repository.GetForeignTranSettleV2Async(new GetForeignRt() { pForeignTourNo = ((SetForeignSettleV2Rt)ParamIn.bRt).pRefNo });
            if (_u.wRecordCount > 0) {

                String _AgentCode = _u.wLst.Where(q => q.wType == "CUST").FirstOrDefault().wAgentCode;

                var _SettleQuery = from item in _u.wLst
                                   where item.wType == "COMP" && item.wRatio > 0 && item.wForeignTranRID == ((SetForeignSettleV2Rt)ParamIn.bRt).pRowID
                                   group item by new { item.wForeignAgentCode_Display, item.wRatio } into x
                                   select new Model.ForeignSettleModel {

                                       wForeignAgentCode_Display = x.Key.wForeignAgentCode_Display
                                                  ,
                                       wRatio = x.Key.wRatio ?? 0
                                                  ,
                                       wSettleCommissionIn = x.Sum(q => q.wAgentCode == _AgentCode ? q.wSettleCommission : 0) ?? 0
                                                  ,
                                       wSettleCommission = x.Sum(q => q.wAgentCode == _AgentCode ? 0 : q.wSettleCommission) ?? 0
                                                  ,
                                       wSettleRealWinLoss = x.Sum(q => q.wSettleRealWinLoss) ?? 0

                                   };

                ForeignSettleData = new ObservableCollection<Model.ForeignSettleModel>(_SettleQuery);
            } else {
                ForeignSettleData = new ObservableCollection<Model.ForeignSettleModel>();
            }
        }

        private async void CheckSettleDone() {

        }
        #endregion



    }

}