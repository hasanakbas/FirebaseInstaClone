//
//  UploadViewController.swift
//  FirebaseInstaClone
//
//  Created by Hasan Akbaş on 10.07.2025.
//

import UIKit
import PhotosUI
import Firebase

class UploadViewController: UIViewController, PHPickerViewControllerDelegate {
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var commentText: UITextField!
    @IBOutlet weak var uploadButton: UIButton!
    
   
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        imageView.isUserInteractionEnabled = true
        
        let imageRecognizer = UITapGestureRecognizer(target: self, action: #selector(pickImage))
        imageView.addGestureRecognizer(imageRecognizer)
        
        let endEditingGestureRecognizer = UITapGestureRecognizer(target: self, action:#selector( hideKeyboard))
        view.addGestureRecognizer(endEditingGestureRecognizer)
        
        uploadButton.isEnabled = false
    }
    
    @objc func hideKeyboard() {
        view.endEditing(true)
    }
    @objc func pickImage() {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        
        present(picker, animated: true, completion: nil)
        
        self.uploadButton.isEnabled = true
    }
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true, completion: nil)
        
        guard let result = results.first else { return }
        
        if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
            result.itemProvider.loadObject(ofClass: UIImage.self) { image, error in
                if let selectedImage = image as? UIImage {
                    DispatchQueue.main.async {
                        self.imageView.image = selectedImage
                        
                        self.uploadButton.isEnabled = true
                    }
                }
            }
        }
    }
    
    func makeAlert(titleInput: String, messageInput: String) {
        
        let alertController = UIAlertController(title: titleInput, message: messageInput, preferredStyle: UIAlertController.Style.alert)
        let okButton = UIAlertAction(title: "OK", style: UIAlertAction.Style.cancel, handler: nil)
        alertController.addAction(okButton)
        
        present(alertController, animated: true)
    }
    
    @IBAction func actionButtonClicked(_ sender: Any) {
        
      
     
            
        let storage = Storage.storage()
        let storageReference = storage.reference()
        
        let mediaFolder = storageReference.child("media")
        
        if let data = imageView.image?.jpegData(compressionQuality: 0.5) {
            
            let uuid = UUID().uuidString
            
            let imageReference = mediaFolder.child("\(commentText.text!)\(uuid).jpg")
            
            imageReference.putData(data, metadata: nil) { metadata, error in
            
                if error != nil {
                    self.makeAlert(titleInput: "Error!", messageInput: error?.localizedDescription ?? "Error")
                    
                } else {
                    
                    imageReference.downloadURL { url, error in
                        
                        if error == nil {
                            let imageUrl = url?.absoluteString
                            
                            
                            // database
                            
                            let firestoreDatabase = Firestore.firestore()
                            var firestoreReference:  DocumentReference? = nil
                            
                            let firestorePost = ["imageUrl" : imageUrl!, "postedBy": Auth.auth().currentUser!.email!, "postComment": self.commentText.text!,"date": FieldValue.serverTimestamp(),"like": 0] as [String : Any]
                            
                            firestoreReference = firestoreDatabase.collection("Posts").addDocument(data: firestorePost, completion: { error in
                                if error != nil {
                                    
                                    self.makeAlert(titleInput: "Error!", messageInput: error?.localizedDescription ?? "error")
                                } else {
                                    
                                    self.imageView.image = UIImage(named: "tapToSelect.png")
                                    self.commentText.text = ""
                                    self.commentText.placeholder = "comment"
                                    self.tabBarController?.selectedIndex = 0
                                    self.uploadButton.isEnabled = false
                                    
                                }
                            })
                        }
                        }
                    }
                }

            }
        }
        
    }
    

