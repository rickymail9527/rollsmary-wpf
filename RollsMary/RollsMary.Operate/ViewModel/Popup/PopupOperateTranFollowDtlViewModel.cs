using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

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

        private DateTime _LastUpdateDateTime;
        public DateTime LastUpdateDateTime {
            get { return _LastUpdateDateTime; }
            set {
                Set(() => LastUpdateDateTime, ref _LastUpdateDateTime, value);
            }
        }
        #endregion

        private ObservableCollection<GetOpFollowRecordListResult> _OpFollowRecordListResult;
        public ObservableCollection<GetOpFollowRecordListResult> OpFollowRecordListResult {
            get {
                return _OpFollowRecordListResult;
            }
            set {
                Set(() => OpFollowRecordListResult, ref _OpFollowRecordListResult, value);
            }
        }

        private ObservableCollection<GetOperateTableHisListByRowIDResult> _OperateTableHisListByRowIDResult;
        public ObservableCollection<GetOperateTableHisListByRowIDResult> OperateTableHisListByRowIDResult {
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
                       new ModelBase() { bGuid = this.TranNo, bActionType = ActionType.UPDATE },
                       true, ActionType.UPDATE, true, true, false, System.Windows.Controls.ScrollBarVisibility.Auto, Lang.txtOpTranFollowMovement);
        }

        private void OnPopPageCommand(object pItem) {
            string tranNo = (string)pItem;
            CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowDtlView), this.FunctionCd, new ModelBase() { bRefNo = tranNo },
                              false, ActionType.NONE, true, true, false);
        }

        private void OnEidtCommand(object param) {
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

        public void LoadFollowRecord() {
            //測試數據
            OpFollowRecordListResult = new ObservableCollection<GetOpFollowRecordListResult>(new List<GetOpFollowRecordListResult>() {
                new GetOpFollowRecordListResult(){ RomID=1, wTranNo= new ObservableCollection<string>(new List<string>(){"YTA00001","YTA00002","YTA00003" }), wFollowByCName="陳小文", wFollowDateTime = DateTime.Now, wRemark="一直跟進中", wAssignMode="AUTO", wStatus = "OS"},
                new GetOpFollowRecordListResult(){ RomID=2, wTranNo= new ObservableCollection<string>(new List<string>(){"YTA00002" }), wFollowByCName="陳小文", wFollowDateTime = DateTime.Now, wRemark="一直跟進中", wAssignMode="AUTO", wStatus = "OS"},
                new GetOpFollowRecordListResult(){ RomID=3, wTranNo= new ObservableCollection<string>(new List<string>(){"YTA00003" }), wFollowByCName="陳小文", wFollowDateTime = DateTime.Now, wRemark="一直跟進中跟進中跟進中", wAssignMode="AUTO", wStatus = "OS"},
                });

        }
        public void LoadTableHis() {
            //測試數據
            OperateTableHisListByRowIDResult = new ObservableCollection<GetOperateTableHisListByRowIDResult>(new List<GetOperateTableHisListByRowIDResult>() {
                new GetOperateTableHisListByRowIDResult(){ RomID= 1, wTableName="w123", wTableLimit="1-300(限紅350)", wTableAmt="1000", wRolling=123454865, wWinLoss = 12300000, wStatus="O", wType="O", wUpdByCName="陳大文", wUpdt = DateTime.Now},
                new GetOperateTableHisListByRowIDResult(){ RomID= 2, wTableName="w123", wTableLimit="1-300(限紅350)", wTableAmt="1000", wRolling=123454865, wWinLoss = 12300000, wStatus="O", wType="O", wUpdByCName="陳大文", wUpdt = DateTime.Now},
                new GetOperateTableHisListByRowIDResult(){ RomID= 3, wTableName="w123", wTableLimit="1-300(限紅350)", wTableAmt="1000", wRolling=123454865, wWinLoss = 12300000, wStatus="O", wType="O", wUpdByCName="陳大文", wUpdt = DateTime.Now},
                new GetOperateTableHisListByRowIDResult(){ RomID= 4, wTableName="w123", wTableLimit="1-300(限紅350)", wTableAmt="1000", wRolling=123454865, wWinLoss = 12300000, wStatus="O", wType="O", wUpdByCName="陳大文", wUpdt = DateTime.Now},
                new GetOperateTableHisListByRowIDResult(){ RomID= 5, wTableName="w123", wTableLimit="1-300(限紅350)", wTableAmt="1000", wRolling=123454865, wWinLoss = 12300000, wStatus="O", wType="O", wUpdByCName="陳大文", wUpdt = DateTime.Now},
            });
        }
        #endregion
    }

    public class GetOpFollowRecordListResult {
        public long RomID { get; set; }
        public string wFollowByCName { get; set; }
        public DateTime wFollowDateTime { get; set; }
        public string wStatus { get; set; }
        public string wRemark { get; set; }
        public ObservableCollection<string> wTranNo { get; set; }
        public string wAssignMode { get; set; }
    }
    public class GetOperateTableHisListByRowIDResult {
        public long RomID { get; set; }
        public string wTableName { get; set; }
        public string wTableLimit { get; set; }
        public string wTableAmt { get; set; }
        public decimal wWinLoss { get; set; }
        public decimal wRolling { get; set; }
        public string wType { get; set; }
        public string wUpdByCName { get; set; }
        public DateTime wUpdt { get; set; }
        public string wStatus { get; set; }
    }
}
