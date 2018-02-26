using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcMarkerCallingListViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMarkerCallingListViewModel>(TypeKey);
        }

        #region command
        private ICommand __dialCommand;
        public ICommand DialCommand {
            get {
                if (__dialCommand == null) {
                    __dialCommand = new RelayCommand<object>((param) => OnDialCommand(param));
                }
                return __dialCommand;
            }
        }
        #endregion
        #region getter and setter
        private ObservableCollection<IOUCallingListModel> __CallingList;
        public ObservableCollection<IOUCallingListModel> CallingList { get { return __CallingList; } set { Set(() => CallingList, ref __CallingList, value); } }


        private ObservableCollection<GetIOUDialResult> __Hdrlist;
        public ObservableCollection<GetIOUDialResult> Hdrlist { get { return __Hdrlist; } set { Set(() => Hdrlist, ref __Hdrlist, value); } }




        private ObservableCollection<GetIOUDialDtlResult> __DtlList;
        public ObservableCollection<GetIOUDialDtlResult> DtlList { get { return __DtlList; } set { Set(() => DtlList, ref __DtlList, value); } }



        #endregion
        public Service.BaseRepository __repository = new Service.BaseRepository();
        public override void Set_ViewModel() {

        }


        private async void OnDialCommand(object pRecord) {
            IOUCallingListModel _CallingItem = (IOUCallingListModel)pRecord;

            #region Add New Calling 
            if (LoginInfo.wIOUCallingList_RowID == 0) {

                Hdrlist = new ObservableCollection<GetIOUDialResult>();
                Hdrlist.Add(new GetIOUDialResult() {
                    RowID = 0,
                    wAgentCodeIn = _CallingItem.wAgentCodeIn,
                    wAmount = _CallingItem.wAmount,
                    wCurDateTime = DateTime.Now,
                    wCurrCode = _CallingItem.wCurrCode,
                    wGuid = "",
                    wUpdBy = LoginInfo.wUserRid ?? 0,
                    wUpdDt = DateTime.Now
                });

                DtlList = new ObservableCollection<GetIOUDialDtlResult>();
                //if (this.DtlList == null || DtlList.Count() == 0) {
                //    foreach (var item in CallingList) {
                //        DtlList.Add(new GetIOUDialDtlResult() {
                //            RowID = 0,
                //            wAgentCodeIn = item.wAgentCodeIn,
                //            wKey = "",
                //            wRefRID = 0,
                //            wStatus = "",
                //            wType = "AGENT",
                //            wUpdBy = LoginInfo.wUserRid ?? 0,
                //            wUpdDt = DateTime.Now

                //        });
                //    }
                //}

                SetIOUDialRp _rtn = new SetIOUDialRp();
                SetIOUDialRt rt = new SetIOUDialRt() {
                    pHdrData = Hdrlist.ToArray(),
                    pDtlData = DtlList.ToArray()

                };
                _rtn = await __repository.SetIOUDialAsync(rt);

                if (_rtn != null && _rtn.wLst.Count() > 0) {
                    LoginInfo.wIOUCallingList_RowID = _rtn.wLst.FirstOrDefault().RowID ?? 0;
                    this.Hdrlist.FirstOrDefault().RowID = LoginInfo.wIOUCallingList_RowID;

                }

            }
            #endregion

            bool rtnResult = false;
            rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                IVRType = IVRType.CALL_AGENT_IOU,
                pAgentCodeIn = _CallingItem.wAgentCodeIn,
                pUpLvlAgentCodeIn = _CallingItem.wAgentCodeIn,
                pType = "AGENT",
                bData = this.DtlList
            });
            if (rtnResult)
                base.Run_CloseCommand(PopupResultType.Success);

        }





        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            //  string x = SysInfo.CiscoOut.Status;

            //if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Success) {
            //    Load_AgentSummary();
            //    Load_CreditControlLabel();
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Cancel) {
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.POPUPUPLOADFILE.ToString() && pRtnType == PopupResultType.Success) {
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.SETTLEINSTANT && pRtnType == PopupResultType.Success && IsShowPointsStatusDtl) {
            //    LoadPointsStatus();
            //} else if (pFunctionCd == ViewModelCode.AGENTEXT && pRtnType == PopupResultType.Success) {
            //    Load_AgentSummary();
            //    Load_CreditControlLabel();
            //} else if (pFunctionCd == ViewModelCode.AGENTIDENTITYLST.ToString()) {
            //    Load_AgentIdentity();
            //}
        }


    }
}