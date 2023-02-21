using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class GiftLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GiftLstViewModel>(TypeKey);
        }

        private IMasterRepository __repository;

        public GiftLstViewModel(IMasterRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.GIFTLST;
            ModuleTitle = Lang.typeGIFTLST_Core;
            TitleName = Lang.typeGIFTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wName });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = false, pParentPanel = ParentPanel.NormalPanel, pUcList_ShowType = UcListShowType.ListBox, pUcList_ItemList = Share.Global.OptionLst.GiftTypeLst.Options_WO_CASH, pUcList_ItemListName = Lang.txtGiftType });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ShowType = UcListShowType.ListBox, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });

                    __spvm.UcList2VM.SelectedValue = "A";
                }
                return __spvm;
            }
        }

        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {

            if (GiftData.GetChange().Count > 0) {
                ShowDialogMessage(Lang.msgInfoRecUpdated_ConfirmSearch, DialogType.Confirm);
            } else {
                Load_Data();
            }

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            __spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (GiftData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }

            foreach (var item in GiftData.GetChange()) {
                if (string.IsNullOrEmpty(item.wName)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.txtMsgInfoPlsInput, Lang.wName));
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetGiftResult)param));
                }
                return __DelCommand;
            }
        }

        #endregion

        #region Data Binding

        private DataList<GetGiftResult> __GiftData = new DataList<GetGiftResult>();
        public DataList<GetGiftResult> GiftData { get { return __GiftData; } set { Set(() => GiftData, ref __GiftData, value); } }


        #endregion

        #region Function

        private async void Load_Data() {
            try {
                IsBusy = true;

                GetGiftRp _u = await __repository.GetGift(new GetGiftRt() { pGiftType = SearchPanelVM.UcList1VM.Key, pName = SearchPanelVM.wText1, pStatus = SearchPanelVM.UcList2VM.Key });

                if (_u.wRecordCount > 0) {
                    GiftData = new DataList<GetGiftResult>(_u.wLst.OrderByDescending(o => o.wCurDateTime));
                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    GiftData = new DataList<GetGiftResult>();
                }


            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

            GiftData.Add(new GetGiftResult() {
                wGiftType = "POINTS",
                wName = "",
                wValue = 0,
                wRemark = "",
                wStatus = 'A',
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCurDateTime = DateTime.UtcNow.AddHours(8),
            });

        }

        private void Del_Data(GetGiftResult pItem) {
            GiftData.Remove(pItem);
        }

        private void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetGiftResult> UpdateData = GiftData.GetChange();
                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }
                string _u = __repository.SetGift(new SetGiftRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u == "OK") {
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pFunctionCd == "Pop_Dialog_Message") {
                if (pRtnType == PopupResultType.Success) {
                    //Load_Data();
                    Run_Base_Command(CommandLst.SearchCommand);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion



    }



}