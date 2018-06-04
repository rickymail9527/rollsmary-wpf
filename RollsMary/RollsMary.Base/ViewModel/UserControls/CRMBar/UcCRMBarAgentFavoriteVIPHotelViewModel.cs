using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentFavoriteVIPHotelViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentFavoriteVIPHotelViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties

        public UcCRMBarAgentFavoriteVIPHotelViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.SMS_AGENTTYPE;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-acc-info@2x.png";
        }

        #region commands


        #endregion commands

        #region getters and setters
        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
            }
        }

        private string __wTitle;
        public string wTitle {
            get { return __wTitle; }
            set {
                Set(() => wTitle, ref __wTitle, value);
            }
        }

        private string __wTitleImage;
        public string wTitleImage {
            get { return __wTitleImage; }
            set {
                Set(() => wTitleImage, ref __wTitleImage, value);
            }
        }

        private string __wCName_R1;
        public string wCName_R1 {
            get { return __wCName_R1; }
            set {
                Set(() => wCName_R1, ref __wCName_R1, value);
            }
        }

        private string __wCName_R2;
        public string wCName_R2 {
            get { return __wCName_R2; }
            set {
                Set(() => wCName_R2, ref __wCName_R2, value);
            }
        }

        private string __wCName_R3;
        public string wCName_R3 {
            get { return __wCName_R3; }
            set {
                Set(() => wCName_R3, ref __wCName_R3, value);
            }
        }

        private string __wCName_R4;
        public string wCName_R4 {
            get { return __wCName_R4; }
            set {
                Set(() => wCName_R4, ref __wCName_R4, value);
            }
        }

        private string __wCName_R5;
        public string wCName_R5 {
            get { return __wCName_R5; }
            set {
                Set(() => wCName_R5, ref __wCName_R5, value);
            }
        }

        private int __wCheckin_R1;
        public int wCheckin_R1 {
            get { return __wCheckin_R1; }
            set {
                Set(() => wCheckin_R1, ref __wCheckin_R1, value);
            }
        }

        private int __wCheckin_R2;
        public int wCheckin_R2 {
            get { return __wCheckin_R2; }
            set {
                Set(() => wCheckin_R2, ref __wCheckin_R2, value);
            }
        }

        private int __wCheckin_R3;
        public int wCheckin_R3 {
            get { return __wCheckin_R3; }
            set {
                Set(() => wCheckin_R3, ref __wCheckin_R3, value);
            }
        }

        private int __wCheckin_R4;
        public int wCheckin_R4 {
            get { return __wCheckin_R4; }
            set {
                Set(() => wCheckin_R4, ref __wCheckin_R4, value);
            }
        }

        private int __wCheckin_R5;
        public int wCheckin_R5 {
            get { return __wCheckin_R5; }
            set {
                Set(() => wCheckin_R5, ref __wCheckin_R5, value);
            }
        }

        private string __wHotelName_R1;
        public string wHotelName_R1 {
            get { return __wHotelName_R1; }
            set {
                Set(() => wHotelName_R1, ref __wHotelName_R1, value);
            }
        }
        private string __wHotelName_R2;
        public string wHotelName_R2 {
            get { return __wHotelName_R2; }
            set {
                Set(() => wHotelName_R2, ref __wHotelName_R2, value);
            }
        }

        private string __wHotelName_R3;
        public string wHotelName_R3 {
            get { return __wHotelName_R3; }
            set {
                Set(() => wHotelName_R3, ref __wHotelName_R3, value);
            }
        }

        private string __wHotelName_R4;
        public string wHotelName_R4 {
            get { return __wHotelName_R4; }
            set {
                Set(() => wHotelName_R4, ref __wHotelName_R4, value);
            }
        }
        private string __wHotelName_R5;
        public string wHotelName_R5 {
            get { return __wHotelName_R5; }
            set {
                Set(() => wHotelName_R5, ref __wHotelName_R5, value);
            }
        }

        private int __wHotelCheckin_R1;
        public int wHotelCheckin_R1 {
            get { return __wHotelCheckin_R1; }
            set {
                Set(() => wHotelCheckin_R1, ref __wHotelCheckin_R1, value);
            }
        }

        private int __wHotelCheckin_R2;
        public int wHotelCheckin_R2 {
            get { return __wHotelCheckin_R2; }
            set {
                Set(() => wHotelCheckin_R2, ref __wHotelCheckin_R2, value);
            }
        }

        private int __wHotelCheckin_R3;
        public int wHotelCheckin_R3 {
            get { return __wHotelCheckin_R3; }
            set {
                Set(() => wHotelCheckin_R3, ref __wHotelCheckin_R3, value);
            }
        }

        private int __wHotelCheckin_R4;
        public int wHotelCheckin_R4 {
            get { return __wHotelCheckin_R4; }
            set {
                Set(() => wHotelCheckin_R4, ref __wHotelCheckin_R4, value);
            }
        }

        private int __wHotelCheckin_R5;
        public int wHotelCheckin_R5 {
            get { return __wHotelCheckin_R5; }
            set {
                Set(() => wHotelCheckin_R5, ref __wHotelCheckin_R5, value);
            }
        }




        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }

        private bool __IsShowComp = false;
        public bool IsShowComp { get { return __IsShowComp; } set { Set(() => IsShowComp, ref __IsShowComp, value); } }

        private bool __IsShowHotel = false;
        public bool IsShowHotel { get { return __IsShowHotel; } set { Set(() => IsShowHotel, ref __IsShowHotel, value); } }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowCompVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowCompVM {
            get {
                if (__UcSubHeaderShowCompVM == null) {
                    __UcSubHeaderShowCompVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowCompVM.wSubTitle = Lang.txtComp_R;
                    __UcSubHeaderShowCompVM.PropertyChanged += __UcSubHeaderShowCompVM_PropertyChanged;
                }
                return __UcSubHeaderShowCompVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowHotelVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowHotelVM {
            get {
                if (__UcSubHeaderShowHotelVM == null) {
                    __UcSubHeaderShowHotelVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowHotelVM.wSubTitle = Lang.txtHotel_R;
                    __UcSubHeaderShowHotelVM.PropertyChanged += __UcSubHeaderShowHotelVM_PropertyChanged;
                }
                return __UcSubHeaderShowHotelVM;
            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    __Authorized = Authorized;
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                    new Model.Messages.AuthorizedMessage() { pAuthorized = __Authorized });
                    Show_Detail(pFunctionCd);
                    break;
            }
        }

        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            __Authorized = pAuthorized;
        }
        #endregion public functions

        #region private functions

        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                // 
                case "SHOWTAB":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "CRMBAR_FAVVIPHOTEL";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }
        private void Show_Detail(string DetailTitle) {


            switch (DetailTitle) {
                // 個人資料
                case "SHOWTAB":
                case "CRMBAR_FAVVIPHOTEL":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentFavoriteVIPHotel(wAgentCodeIn);
                    }
                    break;

                case "SHOWCOMP":
                    IsShowComp = !IsShowComp;

                    break;

                case "SHOWHOTEL":
                    IsShowHotel = !IsShowHotel;

                    break;


            }
        }


        public async void GetAgentFavoriteVIPHotel(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {
                IsBusy = true;

                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn
                };
                try {
                    GetAgentFavoriteVIPHotelRp _rtn = await __repository.GetAgentFavoriteVIPHotelAsync(_rt);
                    if (_rtn.wData != null) {
                        SUNCRM_GetAgentFavoriteVIPHotelResult AgentFavoriteVIPHotel = new SUNCRM_GetAgentFavoriteVIPHotelResult();
                        AgentFavoriteVIPHotel = _rtn.wData.FirstOrDefault();

                        if (AgentFavoriteVIPHotel != null) {
                            wCheckin_R1 = AgentFavoriteVIPHotel.wCheckin_R1 ?? 0;
                            wCheckin_R2 = AgentFavoriteVIPHotel.wCheckin_R2 ?? 0;
                            wCheckin_R3 = AgentFavoriteVIPHotel.wCheckin_R3 ?? 0;
                            wCheckin_R4 = AgentFavoriteVIPHotel.wCheckin_R4 ?? 0;
                            wCheckin_R5 = AgentFavoriteVIPHotel.wCheckin_R5 ?? 0;
                            wCName_R1 = AgentFavoriteVIPHotel.wCName_R1;
                            wCName_R2 = AgentFavoriteVIPHotel.wCName_R2;
                            wCName_R3 = AgentFavoriteVIPHotel.wCName_R3;
                            wCName_R4 = AgentFavoriteVIPHotel.wCName_R4;
                            wCName_R5 = AgentFavoriteVIPHotel.wCName_R5;
                            wHotelCheckin_R1 = AgentFavoriteVIPHotel.wHotelCheckin_R1;
                            wHotelCheckin_R2 = AgentFavoriteVIPHotel.wHotelCheckin_R2;
                            wHotelCheckin_R3 = AgentFavoriteVIPHotel.wHotelCheckin_R3;
                            wHotelCheckin_R4 = AgentFavoriteVIPHotel.wHotelCheckin_R4;
                            wHotelCheckin_R5 = AgentFavoriteVIPHotel.wHotelCheckin_R5;
                            wHotelName_R1 = AgentFavoriteVIPHotel.wHotelName_R1;
                            wHotelName_R2 = AgentFavoriteVIPHotel.wHotelName_R2;
                            wHotelName_R3 = AgentFavoriteVIPHotel.wHotelName_R3;
                            wHotelName_R4 = AgentFavoriteVIPHotel.wHotelName_R4;
                            wHotelName_R5 = AgentFavoriteVIPHotel.wHotelName_R5;
                        }

                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }
        void __UcSubHeaderShowCompVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWCOMP");
                    break;
            }
        }

        void __UcSubHeaderShowHotelVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWHOTEL");
                    break;
            }
        }
        #endregion private functions
    }
}
