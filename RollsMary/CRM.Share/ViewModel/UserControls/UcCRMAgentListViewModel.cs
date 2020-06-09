using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Share.ViewModel.UserControls {

    public class UcCRMAgentListViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            AgentList.Clear();
            if (UcAgentVM != null) {
                UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                UcAgentVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMAgentListViewModel>(TypeKey);
            /**************************************************************/
        }

        public BaseRepository __repository = new BaseRepository();
        private bool AgentLock = false;

        public UcCRMAgentListViewModel() {
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAGENTLIST;
            ModuleTitle = "Uc AgentList";
        }

        private string _wAgentList_Text = RollsMary.Share.Resources.Lang.global_txtAgent;

        public string wAgentList_Text {
            get { return _wAgentList_Text; }
            set {
                _wAgentList_Text = value;
            }
        }

        private UcAgentViewModel __UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.wAgentCodeText = wAgentList_Text;
                    UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                    //LoadAgentResult(LoginInfo.wLineGrp, UcAgentVM.wAgentCode, UcAgentVM.wAgentCodeIn, LoginInfo.wCompNo, LoginInfo.wUserRid, "", LoginInfo.wLocation);
                    AgentList = new ObservableCollection<GetAgentByAgentCodeResult>();
                }
                return __UcAgentVM;
            }
        }

        private List<GetAgentByAgentCodeResult> __SelectedItems;
        public List<GetAgentByAgentCodeResult> SelectedItems { get { return __SelectedItems; } set { Set(() => SelectedItems, ref __SelectedItems, value); } }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (!AgentLock) {
                if (e.PropertyName == "AgentData") {
                    if (UcAgentVM.AgentData != null) {
                        ResetAgentResult();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgInfoAgentNotFound);
                    }
                }
            }
        }

        #region DataBinding

        private ObservableCollection<GetAgentByAgentCodeResult> __AgentList;
        private Visibility __IsShowListBox;
        private bool __wIsEnabled;

        public ObservableCollection<GetAgentByAgentCodeResult> AgentList {
            get { return __AgentList; }
            set {
                Set(() => AgentList, ref __AgentList, value);
            }
        }

        public Visibility IsShowListBox {
            get { return __IsShowListBox; }
            set { Set(() => IsShowListBox, ref __IsShowListBox, value); }
        }

        public bool wIsEnabled {
            get { return __wIsEnabled; }
            set { Set(() => wIsEnabled, ref __wIsEnabled, value); }
        }

        #endregion DataBinding

        private ICommand __ItemRemoveCommand;

        public ICommand ItemRemoveCommand {
            get {
                if (__ItemRemoveCommand == null) {
                    __ItemRemoveCommand = new RelayCommand<GetAgentByAgentCodeResult>((value) => RemoveItem(value));
                }
                return __ItemRemoveCommand;
            }
        }

        #region private functions

        private async void LoadAgentResult(string sLineGrp, string sAgentCode, string sAgentCodeIn, int sCompNo, long? sUserRid, string sIncludeTerminate, string sLocation) {
            GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                pLineGrp = sLineGrp,
                pAgentCode = sAgentCode,
                pAgentCodeIn = sAgentCodeIn,
                pCompNo = sCompNo,
                pUserRid = sUserRid,
                pIncludeTerminate = sIncludeTerminate,
                pLocation = sLocation,
                bIp = LoginInfo.wCurrentIp
            };
            GetAgentByAgentCodeRp _u = await __repository.GetAgentByAgentCode(_rt);
            if (_u.wRecordCount > 0) {
                AgentList = new ObservableCollection<GetAgentByAgentCodeResult>(_u.wLst);
            } else {
                AgentList = new ObservableCollection<GetAgentByAgentCodeResult>();
            }
        }

        private void ResetAgentResult() {
            if (AgentList.Count > 0) {
                if (AgentList.Where(e => e.wAgentCodeIn.Equals(UcAgentVM.AgentData.wAgentCodeIn)).FirstOrDefault() == null) {
                    AgentList.Add(new GetAgentByAgentCodeResult() {
                        wAgentCode = UcAgentVM.AgentData.wAgentCode,
                        wAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn,
                        wCName = UcAgentVM.AgentData.wCName
                    });
                }
            } else {
                AgentList.Add(new GetAgentByAgentCodeResult() {
                    wAgentCode = UcAgentVM.AgentData.wAgentCode ?? "",
                    wAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn ?? "",
                    wCName = UcAgentVM.AgentData.wCName ?? ""
                });
            }
            AgentLock = true;
            UcAgentVM.AgentData = null;
            AgentLock = false;
        }

        private void RemoveItem(GetAgentByAgentCodeResult pRecord) {
            if (pRecord != null) {
                AgentList.Remove(pRecord);
            }
        }

        public void Reset() {
            UcAgentVM.Reset();
            AgentList.Clear();
        }

        #endregion private functions

        public void AppendAgentLst(List<GetAgentByAgentCodeResult> lst) {
            if (AgentList == null || lst == null) return;
            lst.ForEach(e => AgentList.Add(e));
        }

        public override string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = string.Empty;
            if (AgentList != null && AgentList.Count() > 0) {
                foreach (var item in AgentList) {
                    if (!string.IsNullOrEmpty(_desc)) {
                        _desc += ",";
                    }
                    _desc += string.Format("({0}){1}", item.wAgentCode, item.wCName);
                }
            }
            return new ShortSearchPanelItemModel() { ItemTitle = wAgentList_Text, ItemValue = _desc };
        }
    }
}