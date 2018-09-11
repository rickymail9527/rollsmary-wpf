using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;

namespace WpfControls.Editors {
    [TemplatePart(Name = ImageDragDrop.DroppableImage, Type = typeof(Image))]
    [TemplatePart(Name = ImageDragDrop.DroppableImageArea, Type = typeof(Border))]
    public class ImageDragDrop : Control {
 
        #region "Fields"
        public const string DroppableImage = "Droppable_Image";
        public const string DroppableImageArea = "Droppable_Image_Area";

        public static readonly DependencyProperty ImageSourceProperty = DependencyProperty.Register("ImageSource", typeof(BitmapImage), typeof(ImageDragDrop), new FrameworkPropertyMetadata(null,FrameworkPropertyMetadataOptions.BindsTwoWayByDefault));
        public static readonly DependencyProperty ImagePathProperty = DependencyProperty.Register("ImagePath", typeof(string), typeof(ImageDragDrop), new FrameworkPropertyMetadata(string.Empty));
        public static readonly DependencyProperty Image1PathProperty = DependencyProperty.Register("Image1Path", typeof(string), typeof(ImageDragDrop), new FrameworkPropertyMetadata(string.Empty, FrameworkPropertyMetadataOptions.BindsTwoWayByDefault));

        private Image _droppedImage;
        private Border _droppableImageArea;
        private BindingEvaluator _bindingEvaluator;

        #endregion

        #region Constructor

        public ImageDragDrop() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(ImageDragDrop), new FrameworkPropertyMetadata(typeof(ImageDragDrop)));
            
        }

        #endregion

        #region Properties

        public BindingEvaluator BindingEvaluator {
            get { return _bindingEvaluator; }
            set { _bindingEvaluator = value; }
        }

        public Image DroppedImage {
            get { return _droppedImage; }
            set { _droppedImage = value; }
        }

        public Border DroppedImageArea {
            get { return _droppableImageArea; }
            set { _droppableImageArea = value; }
        }

        public BitmapImage ImageSource {
            get { return (BitmapImage)GetValue(ImageSourceProperty); }

            set {
                SetValue(ImageSourceProperty, value);
                SetImageFromSource(value);
            }
        }

        public string ImagePath {
            get { return (string)GetValue(ImagePathProperty); }

            set { SetValue(ImagePathProperty, value); }
        }

        public string Image1Path {
            get { return (string)GetValue(Image1PathProperty); }

            set { SetValue(Image1PathProperty, value); }
        }

        #endregion

        #region Methods

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();
            DroppedImageArea = Template.FindName(DroppableImageArea, this) as Border;
            DroppedImage = Template.FindName(DroppableImage, this) as Image;
            //BindingEvaluator = new BindingEvaluator(new Binding(DisplayMember));

            if (DroppedImageArea != null) {
                DroppedImageArea.DragOver += DropBox_DragOver;
                DroppedImageArea.DragLeave += DropBox_DragLeave;
                DroppedImageArea.Drop += DropBox_Drop;
                DroppedImageArea.Width = 400;
                DroppedImageArea.Height = 400;
                DroppedImageArea.AllowDrop = true;
            }

        }

        private void DropBox_DragOver(object sender, DragEventArgs e) {
            if (e.Data.GetDataPresent(DataFormats.FileDrop)) {
                e.Effects = DragDropEffects.Copy;
                //var listbox = sender as ListBox;
                //listbox.Background = new SolidColorBrush(Color.FromRgb(155, 155, 155));
            } else {
                e.Effects = DragDropEffects.None;
            }
        }

        private void DropBox_DragLeave(object sender, DragEventArgs e) {
        }

        private void DropBox_Drop(object sender, DragEventArgs e) {
            if (e.Data.GetDataPresent(DataFormats.FileDrop)) {
                string[] files = (string[])e.Data.GetData(DataFormats.FileDrop);

                foreach (string filePath in files) {
                    //SetImage(filePath);
                    ImagePath = filePath;
                    break;
                }
            }
        }

        private void SetImageFromSource(BitmapImage image) {
            DroppedImage.Source = image;
        }
        private void SetImageFromPath(string filePath) {
            if (string.IsNullOrEmpty(filePath))
                return;

            Byte[] __fileData = null;
            MemoryStream ms = new MemoryStream();
            string extension = System.IO.Path.GetExtension(filePath).ToLower();
            __fileData = File.ReadAllBytes(filePath);
            BitmapImage img = new BitmapImage();
            var fileTypeimage = new Image();
            if (extension == ".jpeg" || extension == ".png" || extension == ".jpg" || extension == ".gif") {
                ms = new MemoryStream(__fileData);
                ms.Seek(0, SeekOrigin.Begin);
                img.BeginInit();
                img.StreamSource = ms;
                img.EndInit();
                ImageSource = img;
                DroppedImage.Source = ImageSource;
            }
        }

        #endregion
    }
}
