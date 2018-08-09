using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    /// 詳情
    /// </summary>
    public class PopupOperateCompShareLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateCompShareLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupOperateCompShareLstViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPERATECOMPSHARELST;
            ModuleTitle = Lang.typePOPUPOPERATECOMPSHARELST_Core;
            SetDtlTitleName(Lang.typePOPUPOPERATECOMPSHARELST_Core);
            base.Set_ViewModel();

        }
        public override void Preload() {
            LoadData();
            base.Preload();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam != null && pParam.bData != null && pParam.bData is GetOperateCompDtlResult) {
                GetOperateCompDtlResult _select = pParam.bData as GetOperateCompDtlResult;
                ParamIn.bAgentCodeIn = _select.wAgentCodeIn;
                PopupClose(true);
            }
        }
        #endregion

        #region seter and geter
        private ICommand _SelectCommand;
        public ICommand SelectCommand {
            get {
                if (_SelectCommand == null) {
                    _SelectCommand = new RelayCommand<object>((param) => OnSelect(param));
                }
                return _SelectCommand;
            }
        }

        //private ICommand _CloseCommand;
        //public ICommand CloseCommand {
        //    get {
        //        if (_CloseCommand == null) {
        //            _CloseCommand = new RelayCommand(() => PopupClose(false));
        //        }
        //        return _CloseCommand;
        //    }
        //}

        private ObservableCollection<GetOperateCompDtlResult> _OperateCompDtlLst;
        public ObservableCollection<GetOperateCompDtlResult> OperateCompDtlLst {
            get { return _OperateCompDtlLst; }
            set { Set(() => OperateCompDtlLst, ref _OperateCompDtlLst, value); }
        }
        #endregion

        #region function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetOperateCompDtlRt _rt = new GetOperateCompDtlRt {
                    pStatus = 'A',
                    bPageNum = 0,
                    bPageSize = int.MaxValue
                };
                var _rp = await __repositoryDb.GetOperateCompDtl(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        OperateCompDtlLst = new ObservableCollection<GetOperateCompDtlResult>(_rp.wLst);
                    } else {
                        if (OperateCompDtlLst != null) {
                            OperateCompDtlLst.Clear();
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

        private void OnSelect(object param) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = param, bActionType = ActionType.EDIT });
        }
        #endregion
    }
}