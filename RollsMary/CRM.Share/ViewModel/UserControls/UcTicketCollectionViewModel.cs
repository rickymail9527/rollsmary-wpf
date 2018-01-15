//using CRM.Share.ShareService;
using CRM.Share.ShareService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;

namespace CRM.Share.ViewModel.UserControls {

    public class UcTicketCollectionViewModel : ViewModelBase {
        private GetTicketCollectionPoint_ShareRt d = new GetTicketCollectionPoint_ShareRt() { bIp = LoginInfo.wCurrentIp };

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTicketCollectionViewModel>(TypeKey);
            /**************************************************************/
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "";// ViewModelCode.UCTICEKTCOLLECTION;
            ModuleTitle = "Uc Ticket Collection";
            IsEnable = true;
            //LoadTicketCollectionPoint();
        }

        private ObservableCollection<Option> _ticketCollectionPointLst;

        public ObservableCollection<Option> TicketCollectionPointLst {
            get { return this._ticketCollectionPointLst; }
            set {
                Set(() => TicketCollectionPointLst, ref _ticketCollectionPointLst, value);
            }
        }

        //private async void LoadTicketCollectionPoint()
        //{
        //    ObservableCollection<Option> ticketCollectionPointList = new ObservableCollection<Option>();
        //    GetTicketCollectionPoint_ShareRp _u = await __shareRepository.GetTicketCollectionPointAsync(new GetTicketCollectionPoint_ShareRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
        //    ticketCollectionPointList.Add(new Option { Title = string.Empty, Key = " " });
        //    if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
        //        foreach (GetTicketCollectionPointResult result in _u.wLst)
        //            ticketCollectionPointList.Add(new Option { Title = result.wName, Key = result.wCode.ToString() });
        //    }
        //    TicketCollectionPointLst = ticketCollectionPointList;
        //}

        #region "getters and setters"

        private bool __isEnable;

        public bool IsEnable {
            get { return this.__isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
                RaisePropertyChanged("IsEnable");
            }
        }

        private string __ticCollPoint;

        public string TicCollPoint {
            get { return this.__ticCollPoint; }
            set {
                Set(() => TicCollPoint, ref __ticCollPoint, value);
                RaisePropertyChanged("TicCollPoint");
            }
        }

        private string __isCollected;

        public string IsCollected {
            get { return this.__isCollected; }
            set {
                Set(() => IsCollected, ref __isCollected, value);
                RaisePropertyChanged("IsCollected");
            }
        }

        private DateTime? __collDate;

        public DateTime? CollDate {
            get { return this.__collDate; }
            set {
                Set(() => CollDate, ref __collDate, value);
                RaisePropertyChanged("CollDate");
            }
        }

        private string __collStaff;

        public string CollStaff {
            get { return this.__collStaff; }
            set {
                Set(() => CollStaff, ref __collStaff, value);
            }
        }

        private string __collRemark;

        public string CollRemark {
            get { return this.__collRemark; }
            set {
                Set(() => CollRemark, ref __collRemark, value);
            }
        }

        private int? __seqNo;

        public int? SeqNo {
            get { return this.__seqNo; }
            set {
                Set(() => SeqNo, ref __seqNo, value);
            }
        }

        #endregion "getters and setters"

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            //LoadTicketCollectionPoint();
            base.Preload();
        }
    }
}