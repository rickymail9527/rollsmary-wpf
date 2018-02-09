using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Resources;
using RollsMary.Master.Service;
using RollsMary.Master.MasterService;
using RollsMary.Share.Global.Constants;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using System;

namespace RollsMary.Master.ViewModel {
    public class RollingEditRefNoViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private MasterRepository _repository = new MasterRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CONTACTHISTORY;
            ModuleTitle = Lang.txtContactRecord;

            //TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {
            wAgentCodeIn = (((RollingTranModel)PopupParam).wAgentCodeIn);
            wTranNo = (((RollingTranModel)PopupParam).wTranNo);
            wAgentCardCodeDisplay = (((RollingTranModel)PopupParam).wAgentCardCodeDisplay);
            wOperateRefNo = (((RollingTranModel)PopupParam).wOperateRefNo);
            wForeignRefNo = (((RollingTranModel)PopupParam).wForeignRefNo);
            wBPlayRefNo = (((RollingTranModel)PopupParam).wBPlayRefNo);
            base.Preload();
        }

        #region Data Binding
        private string _wAgentCodeIn;
        private string _wTranNo;
        private string _wAgentCardCodeDisplay;
        private string _wOperateRefNo;
        private string _wForeignRefNo;
        private string _wBPlayRefNo;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
            }
        }

        public string wAgentCardCodeDisplay {
            get { return _wAgentCardCodeDisplay; }
            set {
                Set(() => wAgentCardCodeDisplay, ref _wAgentCardCodeDisplay, value);
            }
        }

        public string wOperateRefNo {
            get { return _wOperateRefNo; }
            set {
                Set(() => wOperateRefNo, ref _wOperateRefNo, value);
            }
        }

        public string wForeignRefNo {
            get { return _wForeignRefNo; }
            set {
                Set(() => wForeignRefNo, ref _wForeignRefNo, value);
            }
        }

        public string wBPlayRefNo {
            get { return _wBPlayRefNo; }
            set {
                Set(() => wBPlayRefNo, ref _wBPlayRefNo, value);
            }
        }
        #endregion
               
        #region Function

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
        }

    }

}