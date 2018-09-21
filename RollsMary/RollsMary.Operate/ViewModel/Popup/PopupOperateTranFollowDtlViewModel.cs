using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupOperateTranFollowDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateTranFollowDtlViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupOperateTranFollowDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPERATETRANFOLLOWDTL;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            TranNo = ParamIn.bRefNo;
            LoadFollowRecord();
            LoadTableHis();
            base.Preload();
        }
        #endregion

        #region properties
        private string _tranNo = "";
        public string TranNo {
            get { return _tranNo; }
            set {
                Set(() => TranNo, ref _tranNo, value);
            }
        }

        private string _LastUpdateDateTime;
        public string LastUpdateDateTime {
            get { return _LastUpdateDateTime; }
            set {
                Set(() => LastUpdateDateTime, ref _LastUpdateDateTime, value);
            }
        }
        #endregion

        private ObservableCollection<GetOperateTranFollowAllMovementsByRefNoResult> _OpFollowRecordListResult;
        public ObservableCollection<GetOperateTranFollowAllMovementsByRefNoResult> OpFollowRecordListResult {
            get {
                return _OpFollowRecordListResult;
            }
            set {
                Set(() => OpFollowRecordListResult, ref _OpFollowRecordListResult, value);
            }
        }

        private ObservableCollection<GetOperateTableHisListByRefNoResult> _OperateTableHisListByRowIDResult;
        public ObservableCollection<GetOperateTableHisListByRefNoResult> OperateTableHisListByRowIDResult {
            get {
                return _OperateTableHisListByRowIDResult;
            }
            set {
                Set(() => OperateTableHisListByRowIDResult, ref _OperateTableHisListByRowIDResult, value);
            }
        }

        #region Command
        protected RelayCommand<object> _MovementCommand;
        public RelayCommand<object> MovementCommand {
            get {
                return _MovementCommand ??
                       (_MovementCommand =
                           new RelayCommand<object>((param) => OnMovementCommand(param))
                       );
            }
        }

        private RelayCommand<object> __popPageCommand;

        public RelayCommand<object> PopPageCommand {
            get {
                return __popPageCommand ??
                       (__popPageCommand =
                           new RelayCommand<object>(OnPopPageCommand, item => !IsBusy)
                       );
            }
        }
        protected RelayCommand<object> _EidtCommand;
        public RelayCommand<object> EidtCommand {
            get {
                return _EidtCommand ??
                       (_EidtCommand =
                           new RelayCommand<object>((param) => OnEidtCommand(param))
                       );
            }
        }

        #endregion

        #region function
        private void OnMovementCommand(object param) {
            CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowMovementView),
                       this.FunctionCd,
                       new ModelBase() { bData = new List<string>() { this.TranNo }, bActionType = ActionType.UPDATE },
                       true, ActionType.UPDATE, true, true, false, System.Windows.Controls.ScrollBarVisibility.Auto, Lang.txtOpTranFollowMovement);
        }

        private void OnPopPageCommand(object pItem) {
            string tranNo = (string)pItem;
            CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowDtlView), this.FunctionCd, new ModelBase() { bRefNo = tranNo },
                              false, ActionType.NONE, true, true, false);
        }

        private void OnEidtCommand(object param) {
            //未做
            if (param == null) {

            }
        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.OPERATESETTLE:
                    //OperateSettleSave(pParam.bRt as EOperateSettleProcessRt);
                    break;
            }
        }

        public async void LoadFollowRecord() {
            try {
                IsBusy = true;
                var _rt = new GetOperateTranFollowAllMovementsByRefNoRt();
                _rt.pRefNo = ParamIn.bRefNo;

                var _rp = await __repositoryDb.GetOperateTranFollowAllMovementsByRefNo(_rt);
                if (_rp.msg == "OK") {
                    LastUpdateDateTime = _rp.wLastUpdateStr;
                    if (_rp.wRecordCount > 0) {
                        foreach (var item in _rp.wLst) {
                            if (!string.IsNullOrWhiteSpace(item.wRefNoLst)) {
                                item.wRefNos = item.wRefNoLst.Split('、').Where(w => !string.IsNullOrWhiteSpace(w)).ToList();
                            }
                        }
                        OpFollowRecordListResult = new ObservableCollection<GetOperateTranFollowAllMovementsByRefNoResult>(_rp.wLst);
                    } else {
                        if (OpFollowRecordListResult != null) {
                            OpFollowRecordListResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }
        public async void LoadTableHis() {

            try {
                IsBusy2 = true;
                var _rt = new GetOperateTableHisListByRefNoRt();
                _rt.pRefNo = ParamIn.bRefNo;

                var _rp = await __repositoryDb.GetOperateTableHisListByRefNo(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        OperateTableHisListByRowIDResult = new ObservableCollection<GetOperateTableHisListByRefNoResult>(_rp.wLst);
                    } else {
                        if (OperateTableHisListByRowIDResult != null) {
                            OperateTableHisListByRowIDResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy2 = false;
            }
        }
        #endregion
    }
}
