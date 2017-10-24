using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Base.ViewModel.Popup {

    public class PopupTeamMemberListViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupListViewModel>(TypeKey);
        }

        public Service.BaseRepository _repository = new Service.BaseRepository();
        public PopupTeamMemberListViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPTEAMMEMBERLIST;
            ModuleTitle = Lang.global_txtLineGrp;
            TitleName = Lang.global_txtLineGrp;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                LoadTeamMemberLst();
            }

            base.Preload();
        }

        private ObservableCollection<GetTeamMemberList_MDDResult> __teamMemberLst;
        public ObservableCollection<GetTeamMemberList_MDDResult> TeamMemberLst { get { return __teamMemberLst; } set { Set(() => TeamMemberLst, ref __teamMemberLst, value); } }

        private string _Title;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private async void LoadTeamMemberLst() {
            IsBusy = true;
            try {

                GetTeamMemberList_MDDRt _rt = new GetTeamMemberList_MDDRt() {
                    pUsrRID = ParamIn.bRowID
                };

                GetTeamMemberList_MDDRp _rp = await _repository.GetTeamMemberList_MDD(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    TeamMemberLst = new ObservableCollection<GetTeamMemberList_MDDResult>(_rp.wLst);
                    RecordCount = TeamMemberLst.Count;
                }
            } finally {
                IsBusy = false;
            }

        }

    }
}