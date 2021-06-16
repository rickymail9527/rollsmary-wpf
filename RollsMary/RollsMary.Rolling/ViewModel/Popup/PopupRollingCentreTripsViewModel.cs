using RollsMary.Rolling.Service;
using RollsMary.Rolling.RollingService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using RollsMary.Share.Global;
using RollsMary.Base.Model;
using System.Collections.Generic;
using System.Linq;
using GalaSoft.MvvmLight.Command;
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCentreTipsViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCentreTipsViewModel>(TypeKey);
        }

        private IRollingRepository _repository;

        public PopupRollingCentreTipsViewModel(IRollingRepository repository) {
            _repository = repository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPROLLINGTIPS;

            ModuleTitle = Lang.typePOPROLLINGTIPS_Core;
            TitleName = Lang.typePOPROLLINGTIPS_Core;

            base.Set_ViewModel();
        }



        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetRollingCentreInOutResult)param));
                }
                return __DelCommand;
            }
        }


        #region getter and setter

        private string _BatchGuid;
        private string _TranNo;

        private DataList<GetRollingCentreInOutResult> __RollingCentreInOut = new DataList<GetRollingCentreInOutResult>();
        public DataList<GetRollingCentreInOutResult> RollingCentreInOut { get { return __RollingCentreInOut; } set { Set(() => RollingCentreInOut, ref __RollingCentreInOut, value); } }


        #endregion getter and setter



        #region public function
        public override void Preload() {
            base.Preload();
            if (ParamIn != null) {
                _BatchGuid = ((RollingTranModel)ParamIn).wBatchGuid;
                _TranNo = ((RollingTranModel)ParamIn).wTranNo;

                Load_Data(new GetRollingCentreInOutRt() { pBatchGuid = _BatchGuid, pTranNo = _TranNo });
            }
        }
        
        public override void Run_SaveCommand() {

            DataList<GetRollingCentreInOutResult> UpdateData = RollingCentreInOut.GetChange();
            foreach (var item in UpdateData) {
                item.wUpdBy = UpdateUserRid ?? 0;
            }

            Save_Data(new SetRollingCentreInOutRt() { pData = UpdateData.ToArray() });
            base.Run_SaveCommand();
        }
        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        private void Insert_Data() {

            RollingCentreInOut.Add(new GetRollingCentreInOutResult() {
                wBatchGuid = _BatchGuid,
                wTranNo = _TranNo,
                wStatus = 'A',
                wRemark = ""

            });

        }

        private void Del_Data(GetRollingCentreInOutResult pItem) {
            RollingCentreInOut.Remove(pItem);
        }

        private void Save_Data(SetRollingCentreInOutRt pRt) {
            SetRollingCentreInOutRp _rp = _repository.SetRollingCentreInOut(pRt);

            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void Load_Data(GetRollingCentreInOutRt pRt) {
            try {

                GetRollingCentreInOutRp _u = await _repository.GetRollingCentreInOutAsync(pRt);

                if (_u.wRecordCount > 0) {
                    RollingCentreInOut = new DataList<GetRollingCentreInOutResult>(_u.wLst);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }
        #endregion
    }
}
