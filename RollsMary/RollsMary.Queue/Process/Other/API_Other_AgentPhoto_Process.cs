using RollsMary.Queue.DataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherAgentPhoto(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                //string _agentCodeIn = (_apiLog.wReferRID ?? 0).ToString();
                List<GetDocumentByRefRid_QueueResult> _agentPhoto = __info.GetDocumentByRefRid(_apiLog.wReferRID, "AGENT");

                if (_agentPhoto == null || _agentPhoto.Count == 0) {
                    _apiLog.wStatus = "C";
                    _apiLog.wResponse = "GetDocumentByRefRid return nothing";
                }
                else {
                    GetDocumentByRefRid_QueueResult _agentPhoto1 = _agentPhoto.Where(x => x.wType == "APPLICATION").FirstOrDefault();
                    GetDocumentByRefRid_QueueResult _agentPhoto2 = _agentPhoto.Where(x => x.wType == "ID").FirstOrDefault();
                    GetDocumentByRefRid_QueueResult _agentPhoto3 = _agentPhoto.Where(x => x.wType == "PASSPORT").FirstOrDefault();
                    GetDocumentByRefRid_QueueResult _agentPhoto4 = _agentPhoto.Where(x => x.wType == "PHOTO").FirstOrDefault();
                    GetDocumentByRefRid_QueueResult _agentPhoto5 = _agentPhoto.Where(x => x.wType == "SIGNATURE").FirstOrDefault();
                    if (_agentPhoto1 != null) {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto1.wRefRID),
                                                    new XElement("imageNumber", 1),
                                                    new XElement("imageBinary", Convert.ToBase64String(_agentPhoto1.wFileData.ToArray()))
                                                );
                        __res += __wsCrm.CreateImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }
                    else {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto1.wRefRID),
                                                    new XElement("imageNumber", 1)
                                                );
                        __res += __wsCrm.RemoveImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }

                    if (_agentPhoto2 != null) {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto2.wRefRID),
                                                    new XElement("imageNumber", 2),
                                                    new XElement("imageBinary", Convert.ToBase64String(_agentPhoto2.wFileData.ToArray()))
                                                );
                        __res += __wsCrm.CreateImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString());
                    }
                    else {
                        XElement _image = new XElement("contactImage",
                                                new XElement("contact",
                                                    new XElement("recordKey", _agentPhoto2.wRefRID),
                                                    new XElement("imageNumber", 2)
                                                    )
                                                );
                        __res += __wsCrm.RemoveImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }

                    if (_agentPhoto3 != null) {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto3.wRefRID),
                                                    new XElement("imageNumber", 3),
                                                    new XElement("imageBinary", Convert.ToBase64String(_agentPhoto3.wFileData.ToArray()))
                                                );
                        __res += __wsCrm.CreateImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }
                    else {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto3.wRefRID),
                                                    new XElement("imageNumber", 3)
                                                );
                        __res += __wsCrm.RemoveImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }

                    if (_agentPhoto4 != null) {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto4.wRefRID),
                                                    new XElement("imageNumber", 4),
                                                    new XElement("imageBinary", Convert.ToBase64String(_agentPhoto4.wFileData.ToArray()))
                                                );
                        __res += __wsCrm.CreateImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }
                    else {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto4.wRefRID),
                                                    new XElement("imageNumber", 4)
                                                );
                        __res += __wsCrm.RemoveImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }

                    if (_agentPhoto5 != null) {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto5.wRefRID),
                                                    new XElement("imageNumber", 5),
                                                    new XElement("imageBinary", Convert.ToBase64String(_agentPhoto5.wFileData.ToArray()))
                                                );
                        __res += __wsCrm.CreateImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }
                    else {
                        XElement _image = new XElement("contactImage",
                                                    new XElement("recordKey", _agentPhoto5.wRefRID),
                                                    new XElement("imageNumber", 5)
                                                );
                        __res += __wsCrm.RemoveImage("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _image.ToString()) + Environment.NewLine;
                    }

                    _apiLog.wStatus = "C";
                }

                if (!string.IsNullOrEmpty(__postData))
                    _apiLog.wPostData = __postData;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
        }
    }
}
