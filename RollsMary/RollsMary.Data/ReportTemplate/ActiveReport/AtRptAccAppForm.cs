using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptAccTypeUpDn.
    /// </summary>
    public partial class AtRptAccAppForm : DataDynamics.ActiveReports.ActiveReport {

        private List<GetRptAccAppFormResult> _appFormDataLst = new List<GetRptAccAppFormResult>();
        //private BitmapImage _image = new BitmapImage();
        Dictionary<string, BitmapImage> _imageLst = new Dictionary<string, BitmapImage>();

        public AtRptAccAppForm() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            //float _left = float.Parse("0.4");
            //float _top = float.Parse("0.3");
            //float _right = float.Parse("0.4");
            //float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins((float)0.4, (float)0.3, (float)0.4, (float)0.2);
        }

        public void SetParam(List<GetRptAccAppFormResult> _dataLst, Dictionary<string, BitmapImage> _bitImageLst, string _ONTELB) {
            _appFormDataLst = _dataLst;
            _imageLst = _bitImageLst;

            List<GetRptAccAppFormResult> _tmpCheckLst = _appFormDataLst.Where(s => s.wAgentCodeIn_Auth != null).ToList();
            detail.Visible = _tmpCheckLst.Count > 0 ? true : false;
            if (_ONTELB == "N") {
                label1SunCity.Visible = true;
                label1UniGp.Visible = false;
                label53.Visible = true;
                picture1.Visible = true;
                labelUniGrpTerms.Visible = false;

            } else if (_ONTELB == "Y") {
                label1SunCity.Visible = false;
                label1UniGp.Visible = true;
                label53.Visible = false;
                picture1.Visible = false;
                labelUniGrpTerms.Visible = true;
            }

        }


        private void pageFooter_Format(object sender, EventArgs e) {
            if (_appFormDataLst.Count > 0) {
                GetRptAccAppFormResult _rtn = _appFormDataLst.FirstOrDefault();

                //txtHandledByName.Text = _rtn.wHandledByName;
                //txtApprovedByName.Text = _rtn.wApprovedByName;
            }
        }

        private void reportHeader_Format(object sender, EventArgs e) {
            if (_appFormDataLst.Count > 0) {
                GetRptAccAppFormResult _rtn = _appFormDataLst.FirstOrDefault();

                txtAgentCode.Text = _rtn.wAgentCode;
                txtUpAgentCode.Text = _rtn.wUpAgentCode;
                txtCreateDate.Text = _rtn.wCreateDate == null ? "" : _rtn.wCreateDate.Value.ToString(ConstantString.STR_DATE);
                txtComp.Text = _rtn.wCompCName;
                txtReferStaff.Text = string.IsNullOrEmpty(_rtn.wIntroducerStaff) ? "無" : _rtn.wIntroducerStaff;
                txtFollowStaff.Text = _rtn.wFollowStaff;
                txtAccType.Text = _rtn.wAppliedByCName;

                txtType.Text = _rtn.wAcctTypeCName;
                txtCName.Text = _rtn.wCName;
                txtPinyin.Text = _rtn.wPinyin;
                txtNationality.Text = _rtn.wNationalityCName;
                txtIDType.Text = _rtn.wIDTypeCName;
                txtIDNo.Text = _rtn.wIDNo;
                txtPassptExpiry.Text = _rtn.wPassptExpiry == null ? "" : _rtn.wPassptExpiry.Value.ToString(ConstantString.STR_DATE);

                txtTel.Text = _rtn.wTel;
                txtTelSMS_Roll.Text = _rtn.wTelSMS_Roll;
                txtTelSMS.Text = _rtn.wTelSMS;
                txtTelSMS_IOU.Text = _rtn.wTelSMS_IOU;
                txtTelSMS_Exp.Text = _rtn.wTelSMS_Exp;

                txtCreateDate2.Text = _rtn.wCreateDate == null ? "" : _rtn.wCreateDate.Value.ToString(ConstantString.STR_DATETIME);
                txtComp2.Text = _rtn.wCompCName;
                txtApprovedByName.Text = _rtn.wApprovedByName;
                txtApprovedByID.Text = _rtn.wApprovedByID;

                if (_imageLst.Count > 0 && _imageLst.ContainsKey(_rtn.wAgentCodeIn)) {
                    if (_imageLst[_rtn.wAgentCodeIn].StreamSource != null) {
                        SignData.Image = Func.BitmapImage2Bitmap(_imageLst[_rtn.wAgentCodeIn]);
                    }
                }
            }
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(txtAuComm, txtAuCommData);
            CheckField(txtAuExp, txtAuExpData);
            CheckField(txtAuIOU, txtAuIOUData);
            CheckField(txtAuRoom, txtAuRoomData);
            CheckField(txtAuStore, txtAuStoreData);
            CheckField(txtAuTicket, txtAuTicketData);
            CheckField(txtAuShopping, txtAuShoppingData);
            CheckField(txtAuOther, txtAuOtherData);
            UpdateSignTitleField(txtSignTitle, txtAuthIdentity);
            UpdateTitleField(txtDetailTitle, txtAuthIdentity);

            SetAuthItemVisible();

            if (AgentCodeIn_Auth.Text != null) {
                string _agentCodeIn_Auth = AgentCodeIn_Auth.Text.ToString().Trim();
                if (_imageLst.Count > 0 && _imageLst.ContainsKey(_agentCodeIn_Auth)) {
                    if (_imageLst[_agentCodeIn_Auth].StreamSource != null) {
                        AuthSignData.Image = Func.BitmapImage2Bitmap(_imageLst[_agentCodeIn_Auth]);
                    }
                }
            }
        }

        private void CheckField(Label txb, Label txbData) {
            if (txbData == null || txbData.Text == null) return;
            string _text = txbData.Text.ToString().Trim();
            if (_text == "Y") {
                txb.BackColor = System.Drawing.Color.PeachPuff;
            } else {
                txb.BackColor = System.Drawing.Color.Transparent;
            }
        }

        private void UpdateSignTitleField(Label txb, Label txbData) {
            if (txbData == null || txbData.Text == null) return;
            string _text = txbData.Text.ToString().Trim();

            switch (_text) {
                case "BOSS":
                    txb.Text = Lang.txtBossStr + Lang.txtSignatureSample;
                    break;

                default:
                    txb.Text = Lang.global_txtAuthActionCode + Lang.txtSignatureSample;
                    break;
            }
        }

        private void UpdateTitleField(Label txb, Label txbData) {
            if (txbData == null || txbData.Text == null) return;
            string _text = txbData.Text.ToString().Trim();

            switch (_text) {
                case "BOSS":
                    txb.Text = Lang.txtBossStr + " " + Lang.txtBossEName;
                    break;

                default:
                    txb.Text = Lang.global_txtAuthActionCode + " " + Lang.txtAuthActionCodeEName;
                    break;
            }
        }

        private void SetAuthItemVisible() {
            bool _itemVisible = true;

            if (txtAuthIdentity.Text == "BOSS") {
                _itemVisible = false;
            }

            txtAuComm.Visible = _itemVisible;
            txtAuExp.Visible = _itemVisible;
            txtAuIOU.Visible = _itemVisible;
            txtAuRoom.Visible = _itemVisible;
            txtAuStore.Visible = _itemVisible;
            txtAuTicket.Visible = _itemVisible;
            txtAuShopping.Visible = _itemVisible;
            txtAuOther.Visible = _itemVisible;
            txtAuthItem.Visible = _itemVisible;
        }
    }
}
