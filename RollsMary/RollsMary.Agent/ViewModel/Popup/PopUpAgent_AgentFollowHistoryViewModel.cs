using CRM.Data.Helpers;
using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Xml.Linq;

namespace RollsMary.Agent.ViewModel.Popup
{

    public class PopUpAgent_AgentFollowHistoryViewModel : ViewModelBase
    {

        private List<GetAgentFollowHistoryResult> __AgentFollowHistoryData;
        public List<GetAgentFollowHistoryResult> AgentFollowHistoryData
        {
            get
            {
                if (__AgentFollowHistoryData == null)
                    __AgentFollowHistoryData = new List<GetAgentFollowHistoryResult>();

                return __AgentFollowHistoryData;
            }
            private set
            {
                Set(() => AgentFollowHistoryData, ref __AgentFollowHistoryData, value);
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                    _UcPagerVM.PageSize = 10;
                }
                return _UcPagerVM;
            }
        }

        private string _AgentCodeIn;


        private IAgentRepository __repository;

        public override void Cleanup()
        {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpAgent_AgentFollowHistoryViewModel>(TypeKey);
        }

        public PopUpAgent_AgentFollowHistoryViewModel(IAgentRepository pRepository)
        {
            __repository = pRepository;
        }

        public override void Set_ViewModel()
        {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENT_FOLLOWHISTORY;
            ModuleTitle = Lang.txtDetail;
            TitleName = Lang.txtDetail;

            base.Set_ViewModel();
        }

        public override void Preload()
        {
            if (ParamIn != null)
            {
                _AgentCodeIn = ParamIn.bAgentCodeIn;
                LoadData();
            }
            base.Preload();
        }

        //public override bool Before_SaveCommand()
        //{

        //    return base.Before_SaveCommand();
        //}


        //public override void Run_SaveCommand()
        //{
        //    Check_ActionCodeProcess("UPDATE", null);
        //    base.Run_SaveCommand();
        //}


        private async void LoadData()
        {
            if (!string.IsNullOrEmpty(_AgentCodeIn)) {
                GetAgentFollowHistoryRt _rt = new GetAgentFollowHistoryRt() {
                    pAgentCodeIn = _AgentCodeIn,
                    pPageNum = _UcPagerVM.PageNum,
                    pPageSize = _UcPagerVM.PageSize
                };

                GetAgentFollowHistoryRp _rp = await __repository.GetAgentFollowHistoryAsync(_rt);

                if (_rp != null) {
                    if (_rp.msg == "OK" && _rp.wLst != null) {
                        AgentFollowHistoryData = _rp.wLst.ToList();
                        _UcPagerVM.RecordCount = _rp.wRecordCount ?? 0;
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        AgentFollowHistoryData = new List<GetAgentFollowHistoryResult>();
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);

                    }
                }
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if(!string.IsNullOrEmpty(_AgentCodeIn))
                        LoadData();
                    break;
            }
        }

    }
}