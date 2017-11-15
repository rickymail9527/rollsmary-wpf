using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;

using System.Collections.Specialized;
using System.Drawing;
using System.IO;
using System.Xml;
using System.Xml.Linq;
using System.Globalization;
using RollsMary.Share;
using RollsMary.Web.Helpers;
using RollsMary.Web.Api_For_CRM.Models;
using System.Xml.XPath;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Web.Api_For_CRM {
    public partial class ReloadAgentPhoto : System.Web.UI.Page {
        ApiUtil _util = new ApiUtil();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _WebApi = new Data.Infos.WebApi.WebApiInfo();
        int? __errCode = 0;
        string __errMsg = string.Empty;
        NameValueCollection __valCollect;
        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    //Get record key from URL or postdata
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, true);

                    string _agentCode = "";
                    if (__valCollect["agentCode"] is string) _agentCode = __valCollect["agentCode"].ToString().ToUpper();

                    if (string.IsNullOrEmpty(_agentCode)) return;

                    //Get list of records from db by agentcode
                    //if agentcode = ALL, get all photo
                    //use CRM_vmAgentPhoto                

                    List<GetCRMAgentPhotoByAgentCodeResult> _agentphotolst = new List<GetCRMAgentPhotoByAgentCodeResult>();  //GetCRMAgentPhotoByAgentCodeResult  不帶 wRecordCount
                    List<GetCRMAgentPhotoResult> _batchAgentPhotoLst = new List<GetCRMAgentPhotoResult>();                   //GetCRMAgentPhotoResult 帶 wRecordCount
                    RollsMary.Data.WS_CRM.SCCRMAPISoapClient _wsCRM = new RollsMary.Data.WS_CRM.SCCRMAPISoapClient();
                    int _recordscount = 0;
                    int _pageSize = 100;
                    string _returnValue = string.Empty;
                    if (_agentCode == "ALL") {
                        _batchAgentPhotoLst = _WebApi.GetCRMAgentPhoto(new GetEmptyRt() { bPageNum = 1, bPageSize = _pageSize }, ref __errMsg).ToList();  // call [spq].[GetCRMAgentPhoto] 1, _pageSize, 返回值中有 wRecordCount 然後做接下來的 for 循環.. need to do
                        foreach (GetCRMAgentPhotoResult _photo in _batchAgentPhotoLst) {
                            if (_photo.wAppForm != null) {
                                _agentphotolst.Add(_photo.CastWithPropertyNames<GetCRMAgentPhotoByAgentCodeResult>());
                                string _xml = ConverttoXMLstring(_agentphotolst);
                                _wsCRM.CreateImage(_xml);
                                _agentphotolst.Clear();
                            }
                        }
                        if (_batchAgentPhotoLst.Count > 0) _recordscount = _batchAgentPhotoLst.FirstOrDefault().wRecordCount ?? 0;
                        _batchAgentPhotoLst = null;

                        for (int page = 2; page * _pageSize < _recordscount; page++) {
                            _batchAgentPhotoLst = _WebApi.GetCRMAgentPhoto(new GetEmptyRt() { bPageNum = page, bPageSize = _pageSize }, ref __errMsg).ToList();

                            foreach (GetCRMAgentPhotoResult _photo in _batchAgentPhotoLst) {
                                if (_photo.wAppForm != null) {
                                    _agentphotolst.Add(_photo.CastWithPropertyNames<GetCRMAgentPhotoByAgentCodeResult>());
                                    string _xml = ConverttoXMLstring(_agentphotolst);
                                    _wsCRM.CreateImage(_xml);
                                    _agentphotolst.Clear();
                                }
                            }

                            _batchAgentPhotoLst = null;
                        }

                        _returnValue = "GetCRMAgentPhoto:" + _batchAgentPhotoLst.Count.ToString();

                    } else {
                        //string _xml = ConverttoXMLstring((List<GetCRMAgentPhotoResult>)_WebApi.GetCRMAgentPhotoByAgentCode(new GetCRMAgentPhotoByAgentCodeRt() { pAgentCode = _agentCode }, ref __errMsg));  // [spq].[GetCRMAgentPhotoByAgentCode] _agentCode  need to do

                        List<GetCRMAgentPhotoByAgentCodeResult> _CRMAgentPhotoByAgentCodeResult = _WebApi.GetCRMAgentPhotoByAgentCode(new GetCRMAgentPhotoByAgentCodeRt() { pAgentCode = _agentCode }, ref __errMsg);

                        string _xml = ConverttoXMLstring(_CRMAgentPhotoByAgentCodeResult);
                        _wsCRM.CreateImage(_xml);

                        _returnValue = "GetCRMAgentPhotoByAgentCode:" + _CRMAgentPhotoByAgentCodeResult.Count.ToString();
                        
                    }

                    //Log
                    _logUtil.LogApi("ReloadAgentPhoto", __startCallDate, __valCollect, _returnValue);

                    return;
                    //using (StreamWriter sw =File.AppendText("C:\\a\\test.txt"))    {  
                    //    string xml = string.Empty;
                    //    bool alldone = false;
                    //    try {
                    //        if (_agentCode == "ALL") {
                    //            int records = 1000;
                    //            //int recordscount = 10000;
                    //            int recordscount = __wcf.GetSQLReadAgentPhotoCount();
                    //            double lastrecordsleft = Math.Truncate((double)recordscount / records % (recordscount / records) * records);

                    //            for (int i = 0; i <= recordscount / records; i++) {

                    //                using (StreamWriter sw = File.AppendText("C:\\a\\test" + i + ".txt")) {

                    //                    //string xml = ConverttoXMLstring(__wcf.GetVwAgentPhotowRound(records, i).ToList(),records*5);

                    //                    //List<CRM_vwAgentPhoto> list =__wcf.GetVwAgentPhotowRound(records, i).ToList();                                    
                    //                    //xml = ConverttoXMLstring(__wcf.GetSQLVwAgentPhoto((records*i)+1,records*(i+1)));
                    //                    Wcf wcf = new Wcf();
                    //                    if (i == recordscount / records) {
                    //                        //get the rest of the records
                    //                        xml = ConverttoXMLstring(wcf.GetSQLVwAgentPhoto((records * i) + 1, (records * i) + (int)lastrecordsleft));
                    //                    }
                    //                    else {
                    //                        xml = ConverttoXMLstring(wcf.GetSQLVwAgentPhoto((records * i) + 1, records * (i + 1)));
                    //                    }
                    //                    wcf.Dispose();
                    //                    sw.AutoFlush = true;
                    //                    sw.WriteLine(xml);
                    //                    //SendToSvc(ConverttoXMLstring(_agentphotolst));
                    //                    //Response.Write(xml);
                    //                    xml = string.Empty;
                    //                    GC.Collect();

                    //                }

                    //            }

                    //            alldone = true;

                    //        }
                    //        else {
                    //            xml = ConverttoXMLstring(__wcf.GetVwAgentPhotobyAgentCode(_agentCode).ToList());
                    //            using (StreamWriter sw = File.AppendText("C:\\a\\testone.txt")) {
                    //                sw.AutoFlush = true;
                    //                sw.WriteLine(xml);
                    //            }
                    //            alldone = true;
                    //        }

                    //        if (!alldone) {
                    //            Response.Write("No Record");
                    //            return;
                    //        }
                    //        else Response.Write("All done");
                    //    }
                    //    catch (Exception ex) {
                    //        Response.Write(ex.ToString());

                    //        return;
                    //    }
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("ReloadAgentPhoto", __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private string ConverttoXMLstring(List<GetCRMAgentPhotoByAgentCodeResult> _agentphotolst) {
            //put data into data Model, each agent should have 5 records because of 5 photos
            List<CRMAgentPhotoXML> _agentphotoxmllst = new List<CRMAgentPhotoXML>();

            for (int r = 0; r < _agentphotolst.Count; r++) {
                List<string> index = new List<string>();

                if (_agentphotolst[r].wAppForm != null)

                    index.Add("1");

                if (_agentphotolst[r].wIDCopy != null)


                    index.Add("2");

                if (_agentphotolst[r].wPassport != null)
                    index.Add("3");
                if (_agentphotolst[r].wPhoto != null)
                    index.Add("4");
                if (_agentphotolst[r].wSignature != null)
                    index.Add("5");

                for (int i = 0; i < index.Count(); i++) {
                    CRMAgentPhotoXML crmagentphotoobj = new CRMAgentPhotoXML {
                        recordKey = _agentphotolst[r].wAgentCode,
                        imageNumber = index[i].ToString(),
                        //imageBinary = (Convert.ToInt32(index[i]) == 1) && _agentphotolst[r].wAppForm != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wAppForm), 1000)) :
                        //(Convert.ToInt32(index[i]) == 2) && _agentphotolst[r].wIDCopy != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wIDCopy), 1000)) :
                        //(Convert.ToInt32(index[i]) == 3) && _agentphotolst[r].wPassport != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wPassport), 1000)) :
                        //(Convert.ToInt32(index[i]) == 4) && _agentphotolst[r].wPhoto != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wPhoto), 1000)) :
                        //(Convert.ToInt32(index[i]) == 5)&& _agentphotolst[r].wSignature != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wSignature), 1000)) : string.Empty

                        imageBinary = (Convert.ToInt32(index[i]) == 1) && _agentphotolst[r].wAppForm != null ? Convert.ToBase64String(_agentphotolst[r].wAppForm.ToArray()) :
                        (Convert.ToInt32(index[i]) == 2) && _agentphotolst[r].wIDCopy != null ? Convert.ToBase64String(_agentphotolst[r].wIDCopy.ToArray()) :
                        (Convert.ToInt32(index[i]) == 3) && _agentphotolst[r].wPassport != null ? Convert.ToBase64String(_agentphotolst[r].wPassport.ToArray()) :
                        (Convert.ToInt32(index[i]) == 4) && _agentphotolst[r].wPhoto != null ? Convert.ToBase64String(_agentphotolst[r].wPhoto.ToArray()) :
                        (Convert.ToInt32(index[i]) == 5) && _agentphotolst[r].wSignature != null ? Convert.ToBase64String(_agentphotolst[r].wSignature.ToArray()) : string.Empty
                    };
                    _agentphotoxmllst.Add(crmagentphotoobj);

                }
                index.Clear();
            }
            string _xmlstring = string.Empty;
            try {
                XElement _contactimages =
                         new XElement("contactImages",
                             from p in _agentphotoxmllst
                             select new XElement("contactImage",
                                 new XElement("recordKey", p.recordKey),
                                 new XElement("imageNumber", p.imageNumber),
                                 new XElement("imageBinary", p.imageBinary)
                                 ));

                _agentphotoxmllst = null;
                _xmlstring = _contactimages.ToString();
                _contactimages = null;
            } catch (Exception ex) {
                Response.Write(ex.ToString());
            }
            //SendToSvc(_xmlstring);
            return _xmlstring;
        }
        //private string ConverttoXMLstring(List<SQLObj_vwAgentPhoto> _agentphotolst) {
        //    //put data into data Model, each agent should have 5 records because of 5 photos
        //    List<CRMAgentPhotoXML> _agentphotoxmllst = new List<CRMAgentPhotoXML>();



        //    for (int r = 0; r < _agentphotolst.Count; r++) {
        //        List<string> index = new List<string>();

        //        if (_agentphotolst[r].wAppForm != null)

        //            index.Add("1");

        //        if (_agentphotolst[r].wIDCopy != null)


        //            index.Add("2");

        //        if (_agentphotolst[r].wPassport != null)
        //            index.Add("3");
        //        if (_agentphotolst[r].wPhoto != null)
        //            index.Add("4");
        //        if (_agentphotolst[r].wSignature != null)
        //            index.Add("5");

        //        for (int i = 0; i < index.Count(); i++) {
        //            CRMAgentPhotoXML crmagentphotoobj = new CRMAgentPhotoXML {
        //                recordKey = _agentphotolst[r].wAgentCode,
        //                imageNumber = index[i].ToString(),
        //                //imageBinary = (Convert.ToInt32(index[i]) == 1) && _agentphotolst[r].wAppForm != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wAppForm), 1000)) :
        //                //(Convert.ToInt32(index[i]) == 2) && _agentphotolst[r].wIDCopy != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wIDCopy), 1000)) :
        //                //(Convert.ToInt32(index[i]) == 3) && _agentphotolst[r].wPassport != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wPassport), 1000)) :
        //                //(Convert.ToInt32(index[i]) == 4) && _agentphotolst[r].wPhoto != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wPhoto), 1000)) :
        //                //(Convert.ToInt32(index[i]) == 5)&& _agentphotolst[r].wSignature != null ? Convert.ToBase64String(ResizeImagefromBinary((_agentphotolst[r].wSignature), 1000)) : string.Empty

        //                imageBinary = (Convert.ToInt32(index[i]) == 1) && _agentphotolst[r].wAppForm != null ? Convert.ToBase64String(_agentphotolst[r].wAppForm) :
        //              (Convert.ToInt32(index[i]) == 2) && _agentphotolst[r].wIDCopy != null ? Convert.ToBase64String(_agentphotolst[r].wIDCopy) :
        //              (Convert.ToInt32(index[i]) == 3) && _agentphotolst[r].wPassport != null ? Convert.ToBase64String(_agentphotolst[r].wPassport) :
        //              (Convert.ToInt32(index[i]) == 4) && _agentphotolst[r].wPhoto != null ? Convert.ToBase64String(_agentphotolst[r].wPhoto) :
        //              (Convert.ToInt32(index[i]) == 5) && _agentphotolst[r].wSignature != null ? Convert.ToBase64String(_agentphotolst[r].wSignature) : string.Empty


        //            };
        //            _agentphotoxmllst.Add(crmagentphotoobj);

        //        }
        //        index.Clear();
        //    }

        //    string _xmlstring = string.Empty;
        //    try {
        //        XDocument _contactimages = new XDocument(

        //                 new XElement("contactImages",
        //                     from p in _agentphotoxmllst
        //                     select new XElement("contactImage",
        //                         new XElement("recordKey", p.recordKey),
        //                         new XElement("imageNumber", p.imageNumber),
        //                         new XElement("imageBinary", p.imageBinary)
        //                         )
        //                         ));


        //        _agentphotoxmllst = null;
        //        _xmlstring = _contactimages.ToString();
        //        _contactimages = null;

        //    }
        //    catch (Exception ex) {
        //        Response.Write(ex.ToString());
        //    }
        //    //SendToSvc(_xmlstring);
        //    return _xmlstring;
        //}

        private void SendToSvc(string _xmlstring) {
            string _res = string.Empty;
            RollsMary.Data.WS_CRM.SCCRMAPISoapClient _wsCRM = new RollsMary.Data.WS_CRM.SCCRMAPISoapClient();

            if (!string.IsNullOrEmpty(_xmlstring)) {
                _xmlstring = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xmlstring;
                Response.Write(_xmlstring);
                _res += _wsCRM.CreateImage(_xmlstring);
            }

            // Write Api Log
            _util.HttpContextCurrentAppSet("gbFromUO", "Y");
            WriteApiLogRt _log = new WriteApiLogRt() {
                pCompNo = 98,
                pSrc = "CRM",
                pApiName = "ReloadAgentPhoto",
                pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                pPostData = _xmlstring,
                pTranType = "I",
                pResponse = _res,
                pFailCnt = 0,
                pStatus = "O",
                pActionDt = null,
                pType = String.Empty
            };

            _WebApi.WriteApiLog(_log, ref __errCode, ref __errMsg);
        }

        private byte[] ImageToBinary(Image image, System.Drawing.Imaging.ImageFormat format) {
            using (MemoryStream ms = new MemoryStream()) {
                // Convert Image to byte[]
                image.Save(ms, format);
                byte[] imageBytes = ms.ToArray();
                return imageBytes;
            }
        }

        private Image BinaryToImage(byte[] imageBytes) {
            using (MemoryStream ms = new MemoryStream(imageBytes, 0, imageBytes.Length)) {
                // Convert byte[] to Image
                ms.Write(imageBytes, 0, imageBytes.Length);
                Image image = Image.FromStream(ms, true);
                return image;
            }
        }

        private byte[] ResizeImagefromBinary(byte[] b, int minsize) {
            if (b.Count() == 0) return b;
            //convert base64 to image
            Image img = new Bitmap(100, 100);
            try {
                img = BinaryToImage(b);
            } catch (Exception ex) {
                try {
                    using (MemoryStream ms = new MemoryStream(b)) {
                        ms.Seek(0, SeekOrigin.Begin);
                        Bitmap bmp = new Bitmap(ms);
                        img = bmp;
                    }
                } catch (Exception ex1) {
                    return b;
                }
            }
            var size = img.Size;

            if (size.Width >= minsize || size.Height >= minsize) {
                if (size.Width >= size.Height) {
                    // Could be: if (size.Height < minsize) size.Height = minsize;
                    size.Height = minsize;
                    size.Width = (size.Height * img.Width + img.Height - 1) / img.Height;
                } else {
                    size.Width = minsize;
                    size.Height = (size.Width * img.Height + img.Width - 1) / img.Width;
                }
                return ImageToBinary(new Bitmap(img, size), System.Drawing.Imaging.ImageFormat.Jpeg);
            } else
                return b;

        }
    }
}