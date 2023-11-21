using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcDeptCommunicationViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDeptCommunicationViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        public UcDeptCommunicationViewModel() {

        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDEPTCOMMUNICATION;
            ModuleTitle = "Uc Department Communication";
        }

        private string __pAgentCodeIn;
        public string pAgentCodeIn {
            get { return __pAgentCodeIn; }
            set { Set(() => pAgentCodeIn, ref __pAgentCodeIn, value); }
        }

        private string __pFunctionCd;
        public string pFunctionCd {
            get { return __pFunctionCd; }
            set { Set(() => pFunctionCd, ref __pFunctionCd, value); }
        }

        private string __pRefNo;
        public string pRefNo {
            get { return __pRefNo; }
            set { Set(() => pRefNo, ref __pRefNo, value); }
        }

        private long __pRefRid;
        public long pRefRid {
            get { return __pRefRid; }
            set { Set(() => pRefRid, ref __pRefRid, value); LoadData(); }
        }

        private string __pMessage;
        public string pMessage {
            get { return __pMessage; }
            set { Set(() => pMessage, ref __pMessage, value); }
        }

        private long __pUpdatedUsrRid;
        public long pUpdatedUsrRid {
            get { return __pUpdatedUsrRid; }
            set { Set(() => pUpdatedUsrRid, ref __pUpdatedUsrRid, value); }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetDeptCommunicationListResult> __DeptCommunicationList;
        public ObservableCollection<GetDeptCommunicationListResult> DeptCommunicationList {
            get { return __DeptCommunicationList; }
            set {
                Set(() => DeptCommunicationList, ref __DeptCommunicationList, value);
            }
        }

        private async void LoadData() {
            try {
                DeptCommunicationList = new ObservableCollection<GetDeptCommunicationListResult>();
                GetDeptCommunicationListRt _rt = new GetDeptCommunicationListRt();
                _rt.bPageNum = 1;
                _rt.bPageSize = 999;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pFunctionCd = pFunctionCd;
                _rt.pRefRid = pRefRid;
                _rt.pStatus = 'O';
                GetDeptCommunicationListRp _u = await __repository.GetDeptCommunicationListAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        DeptCommunicationList = new ObservableCollection<GetDeptCommunicationListResult>(_u.wLst);
                        //_UcPagerVM.RecordCount = DeptCommunicationList.Select(s => s.wCnt).FirstOrDefault() ?? 0;

                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (DeptCommunicationList != null) {
                            DeptCommunicationList.Clear();
                        }

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        public async Task<bool> SaveMessage() {
            try {
                SetDeptCommunicationRt _rt = new SetDeptCommunicationRt();
                List<SetDeptCommunicationResult> _tmp = new List<SetDeptCommunicationResult>();
                _tmp.Add(new SetDeptCommunicationResult() {
                    RowID = 0,
                    wAgentCodeIn = pAgentCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wFunctionCd = pFunctionCd,
                    wStatus = 'O',
                    wRefNo = pRefNo,
                    wRefRid = pRefRid,
                    wRefTable = "eRemittanceTran",
                    wFmDeptRid = 0,
                    wToDeptRid = 0,
                    wData = pMessage,
                    wCreateBy = pUpdatedUsrRid,
                    wUpdBy = pUpdatedUsrRid,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wUpdDt = DateTime.UtcNow.AddHours(8)
                });
                _rt.pData = _tmp.ToArray();
                _rt.bActionType = 'I';
                _rt.bMainCompNo = LoginInfo.wCompNo;

                SetDeptCommunicationRp _rtn = await __repository.SetDeptCommunicationAsync(_rt);
                if (_rtn.msg == "OK")
                    return true;
                else
                    return false;
            } catch (Exception ex) {
                return false;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }


        public ShortSearchPanelItemModel ToShortItem() {
            throw new NotImplementedException();
        }
    }
}
