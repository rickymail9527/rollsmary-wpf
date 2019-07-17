using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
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
        private bool __IsCalled = false;
        public bool IsCalled { get { return __IsCalled; } set { Set(() => IsCalled, ref __IsCalled, value); } }


        private ObservableCollection<IOUCallingListModel> __CallingList;
        public ObservableCollection<IOUCallingListModel> CallingList { get { return __CallingList; } set { Set(() => CallingList, ref __CallingList, value); } }


        private ObservableCollection<GetIOUDialResult> __Hdrlist;
        public ObservableCollection<GetIOUDialResult> Hdrlist { get { return __Hdrlist; } set { Set(() => Hdrlist, ref __Hdrlist, value); } }




        private ObservableCollection<GetIOUDialDtlResult> __DtlList;
        public ObservableCollection<GetIOUDialDtlResult> DtlList { get { return __DtlList; } set { Set(() => DtlList, ref __DtlList, value); } }




        private decimal __Amount = 0;
        public decimal Amount { get { return __Amount; } set { Set(() => Amount, ref __Amount, value); } }

        private string __Currcode = "";
        public string Currcode { get { return __Currcode; } set { Set(() => Currcode, ref __Currcode, value); } }



        #endregion
        private Service.BaseRepository __repository = new Service.BaseRepository();
        private IVRRepository __IVRrepository = new IVRRepository();
        public override void Set_ViewModel() {

        }


        private async void OnDialCommand(object pRecord) {
            IOUCallingListModel _CallingItem = (IOUCallingListModel)pRecord;

            #region Add New Calling 
            if (LoginInfo.wIOUCallingList_RowID == 0) {

                Hdrlist = new ObservableCollection<GetIOUDialResult>();
                Hdrlist.Add(new GetIOUDialResult() {
                    RowID = 0,
                    wAgentCodeIn = LoginInfo.wIOUCallingList_AgentCodeIn,
                    wAmount = _CallingItem.wAmount,
                    wCurDateTime = DateTime.Now,
                    wCurrCode = _CallingItem.wCurrCode,
                    wGuid = "",
                    wUpdBy = LoginInfo.wUserRid ?? 0,
                    wUpdDt = DateTime.Now
                });

                DtlList = new ObservableCollection<GetIOUDialDtlResult>();
                if (this.DtlList == null || DtlList.Count() == 0) {
                    foreach (var item in CallingList) {
                        DtlList.Add(new GetIOUDialDtlResult() {
                            RowID = 0,
                            wAgentCodeIn = item.wAgentCodeIn,
                            wKey = "",
                            wRefRID = 0,
                            wStatus = "",
                            wType = item.wType,
                            wUpdBy = LoginInfo.wUserRid ?? 0,
                            wUpdDt = DateTime.Now,

                        });
                    }
                }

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
            #region Call Agent PopUp
            if (_CallingItem.wType == "AGENT") {

                if (SysInfo.IsTelB) {
                    rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                        IVRType = IVRType.CALL_AGENT_IOU,
                        pAgentCodeIn = _CallingItem.wAgentCodeIn,
                        pUpLvlAgentCodeIn = _CallingItem.wAgentCodeIn,
                        pType = "AGENT",
                        bData = this.DtlList
                    });
                } else {
                    rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                        IVRType = IVRType.CALL_AGENT_IOU,
                        pAgentCodeIn = _CallingItem.wAgentCodeIn,
                        pUpLvlAgentCodeIn = _CallingItem.wAgentCodeIn,
                        pType = "AGENT",
                        bData = this.DtlList
                    });
                }
                
            } else {
                List<IVRDirectCallingModel> _directCallLst = new List<IVRDirectCallingModel>();
                string _sysType = _CallingItem.wDeptCode == "DEVELOP" ? "MAKER_IVR_MD_TEL" : "MAKER_IVR_CREDIT_TEL";

                var _TelList = SysInfo.mSysTable.Where(x => x.wItemCode == _sysType && x.wType == "SYS").Select(s => s.wValue);

                foreach (var item in _TelList) {
                    //0 = dept name, 1 = name, 2 = tel no.
                    string[] _TelStr = _TelList.FirstOrDefault().Split(':');

                    _directCallLst.Add(new IVRDirectCallingModel() {
                        wAgentCodeIn = _CallingItem.wDeptCode,
                        wDeptName = _TelStr[0],
                        wDisplayName = _TelStr[1],
                        wTel = _TelStr[2],
                        wDialCode = _TelStr[2].Replace("+", "").Split('-')[0]

                    });
                }

                if (_directCallLst.Count > 0)
                    rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRDirectCallView), "", new RollsMary.Base.Model.PopupIVRDirectCallPageModel() {
                        DisplayCName = _directCallLst.FirstOrDefault().wDeptName,
                        IVRType = "IVRMARKER",
                        bData = _directCallLst
                    });

            }
            #endregion
            if (rtnResult)
                base.Run_CloseCommand(PopupResultType.Success);


        }


        public async void LoadCallingList() {
            try {
                //List<GetIOUDialResult> _listhdr = new List<GetIOUDialResult>();
                //List<GetIOUDialDtlResult> _listdtl = new List<GetIOUDialDtlResult>();
                ObservableCollection<IOUCallingListModel> _rtn = new ObservableCollection<IOUCallingListModel>();
                List<IOUCallingListModel> _CallingList = new List<IOUCallingListModel>();
                decimal _amount = 0;
                string _currCode = "";

                GetIOUDialRp _c = await __repository.GetIOUDialAsync(new GetByRowIdRt_Base { RowID = LoginInfo.wIOUCallingList_RowID });
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        Hdrlist = new ObservableCollection<GetIOUDialResult>(_c.wLst.ToList());
                        _currCode = Hdrlist.FirstOrDefault().wCurrCode;
                        _amount = Hdrlist.FirstOrDefault().wAmount;
                    }
                }

                GetIOUDialDtlRp _d = await __repository.GetIOUDialDtlAsync(new GetByRowIdRt_Base { RowID = LoginInfo.wIOUCallingList_RowID });
                if (_c.msg == "OK") {
                    if (_d.wRecordCount > 0) {
                        DtlList = new ObservableCollection<GetIOUDialDtlResult>(_d.wLst.ToList());
                        foreach (var item in DtlList) {
                            _CallingList.Add(new IOUCallingListModel() {
                                RowID = item.RowID,
                                wAgentCodeIn = item.wAgentCodeIn,
                                wKey = item.wKey,
                                IsCalled = (item.wStatus == "1200"),
                                wAgentCName = item.wAgentCName,
                                wAmount = Amount,
                                wStatus = item.wStatus,
                                wAgentCode_Display = item.wAgentCode_Display,
                                wCurrCode = Currcode,
                                wGuid = Hdrlist.FirstOrDefault().wGuid

                            });
                        }
                    }
                }
                _rtn = new ObservableCollection<IOUCallingListModel>(_CallingList);
                this.CallingList = _rtn;

                if (DtlList.Where(x => x.wStatus == "1200").Any()) IsCalled = true;

                Currcode = _currCode;
                Amount = _amount;



            } catch (System.Exception) {

                throw;
            } finally {
                IsBusy = false;
            }
        }




        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {
                List<GetIOUDialDtlResult> _list = new List<GetIOUDialDtlResult>();
                _list = (List<GetIOUDialDtlResult>)pRtn.bData;

                if (_list.Where(x => x.wStatus == "1200").Any()) {
                    string _agentCodeIn = _list.Where(x => x.wStatus == "1200").FirstOrDefault().wAgentCodeIn;

                    this.CallingList.Where(x => x.wAgentCodeIn == _agentCodeIn).FirstOrDefault().IsCalled = true;
                    IsCalled = true;
                }
            }


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);


        }


    }
}