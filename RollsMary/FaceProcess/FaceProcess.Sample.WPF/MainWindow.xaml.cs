using FaceProcess.Share;
using FaceProcess.Share.Models;
using Microsoft.ProjectOxford.Face;
using Newtonsoft.Json;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Windows;

namespace FaceProcess.Sample.WPF {

    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window, INotifyPropertyChanged {

        /// <summary>
        /// Face detection results in list container
        /// </summary>
        private ObservableCollection<FaceModel> __detectedFaceList = new ObservableCollection<FaceModel>();

        /// <summary>
        /// Gets face detection results
        /// </summary>
        public ObservableCollection<FaceModel> DetectedFaceList {
            get {
                return __detectedFaceList;
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        public MainWindow() {
            InitializeComponent();
        }

        private void DetectBtn_Click(object sender, RoutedEventArgs e) {
            DetectedFaceList.Clear();

            string _selectedFile = "";
            Microsoft.Win32.OpenFileDialog dlg = new Microsoft.Win32.OpenFileDialog();
            dlg.DefaultExt = ".jpg";
            dlg.Filter = "Image files(*.jpg) | *.jpg";
            var result = dlg.ShowDialog();

            if (result.HasValue && result.Value) {
                // User picked one image
                var imageInfo = UIHelper.GetImageInfoForRendering(dlg.FileName);
                _selectedFile = dlg.FileName;

                // Call detection REST API
                using (FileStream fileStream = File.OpenRead(_selectedFile)) {
                    using (MemoryStream _m = new MemoryStream()) {
                        fileStream.CopyTo(_m);
                        _m.Position = 0;

                        try {
                            var _response = Share.Func.PostRequest(
                                "http://localhost/FaceProcess.WebAPI/V1/detect_face",
                                JsonConvert.SerializeObject(new DetectFaceModel() {
                                    image_byte_array = _m.ToArray(),
                                    image_width = imageInfo.Item1,
                                    image_height = imageInfo.Item2,
                                    max_image_size = 300
                                })
                            );

                            if (_response != null) {
                                DetectFaceResultModel _dfResult = JsonConvert.DeserializeObject<DetectFaceResultModel>(_response);

                                if (_dfResult != null) {
                                    if (_dfResult.code != "0") {
                                        MessageBox.Show(_dfResult.msg ?? "");
                                        return;
                                    }

                                    foreach (FaceModel _fm in _dfResult.face_list) {
                                        DetectedFaceList.Add(_fm);
                                    }
                                }
                            }
                        } catch (FaceAPIException ex) {
                            return;
                        }
                    }
                }
            }
        }

        private void DetectAndAddNewBtn_Click(object sender, RoutedEventArgs e) {
            DetectedFaceList.Clear();

            string _selectedFile = "";
            Microsoft.Win32.OpenFileDialog dlg = new Microsoft.Win32.OpenFileDialog();
            dlg.DefaultExt = ".jpg";
            dlg.Filter = "Image files(*.jpg) | *.jpg";
            var result = dlg.ShowDialog();

            if (result.HasValue && result.Value) {
                // User picked one image
                var imageInfo = UIHelper.GetImageInfoForRendering(dlg.FileName);
                _selectedFile = dlg.FileName;

                // Call detection REST API
                using (var fileStream = File.OpenRead(_selectedFile)) {
                    try {
                        var _response = (string)null;
                        using (MemoryStream _m = new MemoryStream()) {
                            fileStream.CopyTo(_m);
                            _m.Position = 0;

                            _response = Share.Func.PostRequest(
                                "http://localhost/FaceProcess.WebAPI/V1/detect_face",
                                JsonConvert.SerializeObject(new DetectFaceModel() {
                                    image_byte_array = _m.ToArray(),
                                    image_width = imageInfo.Item1,
                                    image_height = imageInfo.Item2,
                                    max_image_size = 300
                                })
                            );
                        }

                        if (_response != null) {
                            DetectFaceResultModel _dfResult = JsonConvert.DeserializeObject<DetectFaceResultModel>(_response);

                            if (_dfResult != null) {
                                if (_dfResult.code != "0") {
                                    MessageBox.Show(_dfResult.msg ?? "");
                                    return;
                                }

                                foreach (FaceModel _fm in _dfResult.face_list) {
                                    DetectedFaceList.Add(_fm);
                                }

                                if (_dfResult.face_list != null && _dfResult.face_list.Count() > 0) {
                                    _response = Share.Func.PostRequest(
                                        "http://localhost/FaceProcess.WebAPI/V1/add_person",
                                        JsonConvert.SerializeObject(new AddPersonModel() {
                                            group_name = txtPersonName.Text,
                                            image_byte_array = _dfResult.face_list.Select(s => s.ImageArray).FirstOrDefault()
                                        })
                                    );

                                    if (_response != null) {
                                        AddPersonResultModel _apResult = JsonConvert.DeserializeObject<AddPersonResultModel>(_response);

                                        if (_apResult != null && _apResult.code != "0") {
                                            MessageBox.Show(_dfResult.msg ?? "");
                                            return;
                                        }

                                        if (_apResult != null && !string.IsNullOrEmpty(_apResult.person_guid)) {
                                            txtPersonGuid.Text = _apResult.person_guid.ToString();
                                            MessageBox.Show("Success\r\nPerson guid: " + txtPersonName.Text + "(" + _apResult.person_guid + ")");
                                        }
                                    }
                                }
                            }
                        }
                    } catch (FaceAPIException ex) {
                        return;
                    }
                }
            }
        }

        private void DetectAndAddGUIDBtn_Click(object sender, RoutedEventArgs e) {
            DetectedFaceList.Clear();

            string _selectedFile = "";
            Microsoft.Win32.OpenFileDialog dlg = new Microsoft.Win32.OpenFileDialog();
            dlg.DefaultExt = ".jpg";
            dlg.Filter = "Image files(*.jpg) | *.jpg";
            var result = dlg.ShowDialog();

            if (result.HasValue && result.Value) {
                // User picked one image
                var imageInfo = UIHelper.GetImageInfoForRendering(dlg.FileName);
                _selectedFile = dlg.FileName;

                // Call detection REST API
                using (var fileStream = File.OpenRead(_selectedFile)) {
                    try {
                        var _response = (string)null;
                        using (MemoryStream _m = new MemoryStream()) {
                            fileStream.CopyTo(_m);
                            _m.Position = 0;

                            _response = Share.Func.PostRequest(
                                "http://localhost/FaceProcess.WebAPI/V1/detect_face",
                                JsonConvert.SerializeObject(new DetectFaceModel() {
                                    image_byte_array = _m.ToArray(),
                                    image_width = imageInfo.Item1,
                                    image_height = imageInfo.Item2,
                                    max_image_size = 300
                                })
                            );
                        }

                        if (_response != null) {
                            DetectFaceResultModel _dfResult = JsonConvert.DeserializeObject<DetectFaceResultModel>(_response);

                            if (_dfResult != null) {
                                if (_dfResult != null && _dfResult.code != "0") {
                                    MessageBox.Show(_dfResult.msg ?? "");
                                    return;
                                }

                                foreach (FaceModel _fm in _dfResult.face_list) {
                                    DetectedFaceList.Add(_fm);
                                }

                                if (_dfResult.face_list != null && _dfResult.face_list.Count() > 0) {
                                    _response = Share.Func.PostRequest(
                                        "http://localhost/FaceProcess.WebAPI/V1/add_photo",
                                        JsonConvert.SerializeObject(new AddPhotoModel() {
                                            group_guid = txtPersonGuid.Text,
                                            image_byte_array = _dfResult.face_list.Select(s => s.ImageArray).FirstOrDefault()
                                        })
                                    );

                                    //AddFaceToPersonResultModel _addFaceToPersonResult = _fc.AddFaceToPerson("yta", txtPersonGuid.Text, _fmList.Select(s => s.Image).FirstOrDefault(), "554d5aeee0a94075b48eccada3a653fd");

                                    if (_response != null) {
                                        AddPhotoResultModel _apResult = JsonConvert.DeserializeObject<AddPhotoResultModel>(_response);

                                        if (_apResult != null && _apResult.code != "0") {
                                            MessageBox.Show(_dfResult.msg ?? "");
                                            return;
                                        }

                                        if (_apResult != null && !string.IsNullOrEmpty(_apResult.photo_guid)) {
                                            MessageBox.Show("Success\r\nPhoto guid: " + "(" + _apResult.photo_guid + ")");
                                        }
                                    }
                                }
                            }
                        }
                    } catch (FaceAPIException ex) {
                        return;
                    }
                }
            }
        }

        private void IdentifyFaceBtn_Click(object sender, RoutedEventArgs e) {
            DetectedFaceList.Clear();

            string _selectedFile = "";
            Microsoft.Win32.OpenFileDialog dlg = new Microsoft.Win32.OpenFileDialog();
            dlg.DefaultExt = ".jpg";
            dlg.Filter = "Image files(*.jpg) | *.jpg";
            var result = dlg.ShowDialog();

            List<PersonIdentity> _personIdentityList = new List<PersonIdentity>();

            if (result.HasValue && result.Value) {
                // User picked one image
                var imageInfo = UIHelper.GetImageInfoForRendering(dlg.FileName);
                _selectedFile = dlg.FileName;

                // Call detection REST API
                using (var fileStream = File.OpenRead(_selectedFile)) {
                    try {
                        var _response = (string)null;
                        using (MemoryStream _m = new MemoryStream()) {
                            fileStream.CopyTo(_m);
                            _m.Position = 0;

                            _response = Share.Func.PostRequest(
                                "http://localhost/FaceProcess.WebAPI/V1/detect_face",
                                JsonConvert.SerializeObject(new DetectFaceModel() {
                                    image_byte_array = _m.ToArray(),
                                    image_width = imageInfo.Item1,
                                    image_height = imageInfo.Item2,
                                    max_image_size = 300
                                })
                            );
                        }

                        if (_response != null) {
                            DetectFaceResultModel _dfResult = JsonConvert.DeserializeObject<DetectFaceResultModel>(_response);

                            if (_dfResult != null) {
                                if (_dfResult.code != "0") {
                                    MessageBox.Show(_dfResult.msg ?? "");
                                    return;
                                }

                                foreach (FaceModel _fm in _dfResult.face_list) {
                                    DetectedFaceList.Add(_fm);
                                }

                                if (_dfResult.face_list != null && _dfResult.face_list.Count() > 0) {
                                    _response = Share.Func.PostRequest(
                                        "http://localhost/FaceProcess.WebAPI/V1/identify_face",
                                        JsonConvert.SerializeObject(new IdentifyFaceModel() {
                                            photo_guid = _dfResult.face_list.Select(s => s.FaceId).FirstOrDefault()
                                        })
                                    );

                                    if (_response != null) {
                                        IdentifyFaceResultModel _ifResult = JsonConvert.DeserializeObject<IdentifyFaceResultModel>(_response);

                                        if (_ifResult != null && _ifResult.code != "0") {
                                            MessageBox.Show(_dfResult.msg ?? "");
                                            return;
                                        }

                                        _personIdentityList = _ifResult.person_list;
                                    }
                                }
                            }
                        }
                    } catch (FaceAPIException ex) {
                        return;
                    }
                }
            }

            string _personIdentityStr = "";

            if (_personIdentityList != null) {
                foreach (PersonIdentity _pi in _personIdentityList) {
                    _personIdentityStr += _pi.name + "(" + _pi.person_guid + ")\r\n";
                }
            }

            MessageBox.Show(_personIdentityStr);
        }

        //private void InitializeBtn_Click(object sender, RoutedEventArgs e) {
        //    try {
        //        using (FaceCore _fc = new FaceCore()) {
        //            _fc.Initialize("554d5aeee0a94075b48eccada3a653fd");
        //        }
        //    } catch (FaceAPIException ex) {
        //        return;
        //    }
        //}

        //private void TrainBtn_Click(object sender, RoutedEventArgs e) {
        //    try {
        //        using (FaceCore _fc = new FaceCore()) {
        //            _fc.TrainPersonGroup("554d5aeee0a94075b48eccada3a653fd");
        //        }
        //    } catch (FaceAPIException ex) {
        //        return;
        //    }
        //}

        private void GetPersonsFromPersonGroupBtn_Click(object sender, RoutedEventArgs e) {
            try {
                txtHistory.Text = "";
                var _response = Share.Func.PostRequest(
                                         "http://localhost/FaceProcess.WebAPI/V1/list_all_group",
                                         JsonConvert.SerializeObject(new GetAllPersonsModel())
                                     );

                if (_response != null) {
                    GetAllPersonsResultModel _gapResult = JsonConvert.DeserializeObject<GetAllPersonsResultModel>(_response);

                    if (_gapResult != null && _gapResult.code != "0") {
                        MessageBox.Show(_gapResult.msg ?? "");
                        return;
                    }

                    if (_gapResult != null && _gapResult.person_list.Count() > 0)
                        txtHistory.Text += "\r\n------------Group List---------------";
                    foreach (PersonIdentity _pi in _gapResult.person_list) {
                        txtHistory.Text += "\r\n" + _pi.name + "(" + "Cnt: " + _pi.photo_cnt + ", " + _pi.person_guid + ")";
                    }
                }
            } catch (FaceAPIException ex) {
                return;
            }
        }

        private void GetPersonGroupsBtn_Click(object sender, RoutedEventArgs e) {
            try {
                txtHistory.Text = "";
                var _response = Share.Func.PostRequest(
                                         "http://localhost/FaceProcess.WebAPI/V1/list_all_scopes",
                                         JsonConvert.SerializeObject(new GetAllPersonsModel())
                                     );

                if (_response != null) {
                    GetAllPersonGroupsResultModel _gapResult = JsonConvert.DeserializeObject<GetAllPersonGroupsResultModel>(_response);

                    if (_gapResult != null && _gapResult.code != "0") {
                        MessageBox.Show(_gapResult.msg ?? "");
                        return;
                    }

                    if (_gapResult != null && _gapResult.person_group_list.Count() > 0)
                        txtHistory.Text += "\r\n------------Group Group List---------------";
                    foreach (string _pg in _gapResult.person_group_list) {
                        txtHistory.Text += "\r\n" + _pg;
                    }
                }
            } catch (FaceAPIException ex) {
                return;
            }
        }

        private void GetPersonPhotosBtn_Click(object sender, RoutedEventArgs e) {
            try {
                txtHistory.Text = "";
                var _response = Share.Func.PostRequest(
                                         "http://localhost/FaceProcess.WebAPI/V1/list_group_photos",
                                         JsonConvert.SerializeObject(new GetPersonPhotosModel() {
                                             group_guid = txtGetGroupPhotosGuid.Text
                                         })
                                     );

                if (_response != null) {
                    GetPersonPhotosResultModel _gapResult = JsonConvert.DeserializeObject<GetPersonPhotosResultModel>(_response);

                    if (_gapResult != null && _gapResult.code != "0") {
                        MessageBox.Show(_gapResult.msg ?? "");
                        return;
                    }

                    if (_gapResult != null && _gapResult.photo_guid_list.Count() > 0)
                        txtHistory.Text += "\r\n------------Photo List---------------";
                    foreach (string _guid in _gapResult.photo_guid_list) {
                        txtHistory.Text += "\r\n" + _guid;
                    }
                }
            } catch (FaceAPIException ex) {
                return;
            }
        }

        private void DetectGroupByGUIDBtn_Click(object sender, RoutedEventArgs e) {
            try {
                var _response = Share.Func.PostRequest(
                                        "http://localhost/FaceProcess.WebAPI/V1/delete_group",
                                        JsonConvert.SerializeObject(new DeletePersonModel() {
                                            group_guid = txtDeleteGroupGuid.Text
                                        })
                                    );
            } catch (FaceAPIException ex) {
                return;
            }
        }
    }
}