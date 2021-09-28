using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Core.CoreService;
using RollsMary.Core.View;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel.UserControls {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class CiscoBarViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CiscoBarViewModel>(TypeKey);
        }

        public CiscoBarViewModel() {
        }

        public override void Set_ViewModel() {
            ModuleTitle = "";
            TitleName = Lang.txtTelExtAgent;

            base.Set_ViewModel();
        }

        public CiscoDataMessage OriCiscoDataMessage { get; set; }

        private string __telExtAgentName = "";
        public string TelExtDisplayStr { get { return __telExtAgentName; } set { Set(() => TelExtDisplayStr, ref __telExtAgentName, value); } }

        private string __telListStr = "";
        public string TelListStr { get { return __telListStr; } set { Set(() => TelListStr, ref __telListStr, value); } }

        private bool __isReplying = false;
        public bool IsReplying { get { return __isReplying; } set { Set(() => IsReplying, ref __isReplying, value); } }

        private List<GetAgentByTelNoResult> __telExtAgentList = new List<GetAgentByTelNoResult>();
        public List<GetAgentByTelNoResult> TelExtAgentList { get { return __telExtAgentList; } set { __telExtAgentList = value; } }

        private ICommand __telExtAgentCommand;

        public ICommand TelExtAgentCommand {
            get {
                if (__telExtAgentCommand == null) {
                    __telExtAgentCommand = new RelayCommand(OnTelExtAgentCommand);
                }
                return __telExtAgentCommand;
            }
        }

        private async void OnTelExtAgentCommand() {
            //if (OriCiscoDataMessage != null) {
            //    OriCiscoDataMessage.IsAccepted = true;
            //    SysInfo.CiscoIn = new CiscoModel() { Guid = OriCiscoDataMessage.Guid, TelExt = LoginInfo.TelExt };
            //}

            IsReplying = true;

            if (TelExtAgentList.Count() > 0) {
                //Application.Current.Dispatcher.Invoke(new Action(() => { try { CreatePopup(typeof(TelExtView), "", new ModelBase() { bData = TelExtAgentList }, true); } catch { } }));
                await Task.Delay(1);
                CreatePopup(typeof(TelExtView), "", new ModelBase() { bData = TelExtAgentList }, true);
            }

            TelExtAgentList = new List<GetAgentByTelNoResult>();
            TelExtDisplayStr = "";
        }
    }
}