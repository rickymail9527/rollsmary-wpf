using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel
{
    public class CompanyPublicIPViewModel : RollsMary.Base.ViewModel.ViewModelBase
    {

        //Cleanup Action
        public override void Cleanup()
        {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompanyPublicIPViewModel>(TypeKey);
        }

        private IMasterRepository _repository;

        public CompanyPublicIPViewModel(IMasterRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel()
        {
            FunctionCd = ViewModelCode.COMPANY_PUBLIC_IP;
            ModuleTitle = Lang.typeCOMPANY_PUBLIC_IP_Core;
            TitleName = Lang.typeCOMPANY_PUBLIC_IP_Core;

            base.Set_ViewModel();
        }

        public override void Preload()
        {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBPlaySetResult>(pListView);
        //}

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM
        {
            get
            {
                if (_spvm == null)
                {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel
                    {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowCurrCode = false,
                        pCompIsShowLocation = false,
                        pCompIsShowAllCompany = true,
                        pCompIsShowBPlayCompany = false
                    });
                    _spvm.UcCompanyVM.IsBPlayCompany = true;
                    _spvm.UcCompanyVM.IsShowComp = true;
                }
                return _spvm;
            }
        }

        #endregion

        #region Command

        public override bool Before_SearchCommand()
        {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand()
        {

            Load_Data();

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand()
        {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand()
        {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand()
        {

            if (CompanyPublicIPData.GetChange().Count == 0)
            {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand()
        {

            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand
        {
            get
            {
                if (__DelCommand == null)
                {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetCompanyPublicIPResult)param));
                }
                return __DelCommand;
            }
        }

        #endregion

        #region Data Binding

        private DataList<GetCompanyPublicIPResult> __CompanyPublicIPData = null;

        public DataList<GetCompanyPublicIPResult> CompanyPublicIPData { get { return __CompanyPublicIPData; } set { Set(() => CompanyPublicIPData, ref __CompanyPublicIPData, value); } }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion

        #region Function

        private async void Load_Data()
        {
            try
            {
                IsBusy = true;
                //bool _IsAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp(SearchPanelVM.UcCompanyVM.wCompNo);

                //HideColumns = _IsAllSelectRollModeComp ? "" : "3,5,6";
                GetCompanyPublicIPRt _rt = new GetCompanyPublicIPRt() { };

                _rt.wRowID = null;
                _rt.wCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.wSitePublicIP = "";
                _rt.wStatus = null;

                GetCompanyPublicIPRp _u = await _repository.GetCompanyPublicIPList(_rt);

                if (_u.wRecordCount > 0)
                {
                    CompanyPublicIPData = new DataList<GetCompanyPublicIPResult>(_u.wData);
                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                }
                else
                {
                    CompanyPublicIPData = new DataList<GetCompanyPublicIPResult>();
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            }
            finally
            {
                IsBusy = false;
            }
        }

        private void Insert_Data()
        {
            CompanyPublicIPData.Add(new GetCompanyPublicIPResult()
            {
                wCompNo = _spvm.UcCompanyVM.wCompNo,
                wCompanyName = "",
                wSitePublicIP = "",
                wStatus = '0',
                wUsername = LoginInfo.wCageCName,
                wUpdBy = 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCurDateTime = DateTime.UtcNow.AddHours(8)
            });

        }

        private void Del_Data(GetCompanyPublicIPResult pItem)
        {
            CompanyPublicIPData.Remove(pItem);
        }

        private void Save_Data()
        {
            try
            {
                IsBusy = true;
                DataList<GetCompanyPublicIPResult> UpdateData = CompanyPublicIPData.GetChange();
                foreach (var item in UpdateData)
                {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }
                SetCompanyPublicIPRp _u = _repository.SetCompanyPublicIPList(new SetCompanyPublicIPRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });


                if (_u.ErrCode == 0)
                {
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
                else
                {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }

            }
            catch (Exception ex)
            {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            }
            finally
            {
                IsBusy = false;
            }
        }

        #endregion

    }
}
