import UIKit
import UIKit.UIGestureRecognizerSubclass

class KeyboardViewController: UIInputViewController {

    // MARK: - Properties
    var isAutoAlpha = false // Default mode
    var isAutoNum = false
   
    // Views for the keyboard UI
    private let topBarView = UIView()
    private let threeDotButton = UIButton(type: .system)
    private let autoAlphaLabel = UILabel()
    private let autoNumLabel = UILabel()
    
    // The input view (custom keyboard layout)
    private let customInputView = UIView()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Configure the main extension view
        self.view.backgroundColor = UIColor.groupTableViewBackgroundColor
        
        // Add 3-dot button at top right
        setupThreeDotMenu()
        
        // Add custom input area (we'll use system keyboard but intercept keys)
        // Actually, for "Auto Send", we don't need a full custom UI.
        // We just need to listen to key presses and auto-commit.
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // Hide the default system keyboard's toolbar if possible, 
        // but iOS doesn't allow hiding it completely in all apps.
        // We will focus on intercepting keys.
    }

    // MARK: - Setup UI
    private func setupThreeDotMenu() {
        threeDotButton.setTitle("⋮", for: .normal)
        threeDotButton.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        threeDotButton.frame = CGRect(x: self.view.bounds.width - 50, y: 10, width: 40, height: 40)
        threeDotButton.addTarget(self, action: #selector(threeDotTapped), for: .touchUpInside)
        
        // Add labels for status (Auto Alpha / Auto Num)
        autoAlphaLabel.text = "Auto Alpha"
        autoAlphaLabel.font = UIFont.systemFont(ofSize: 12)
        autoAlphaLabel.textColor = .gray
        autoAlphaLabel.frame = CGRect(x: 10, y: 10, width: 100, height: 20)
        
        autoNumLabel.text = "Auto Num"
        autoNumLabel.font = UIFont.systemFont(ofSize: 12)
        autoNumLabel.textColor = .gray
        autoNumLabel.frame = CGRect(x: 10, y: 35, width: 100, height: 20)
        
        self.view.addSubview(threeDotButton)
        self.view.addSubview(autoAlphaLabel)
        self.view.addSubview(autoNumLabel)
    }
    
    @objc private func threeDotTapped() {
        // Toggle modes
        if isAutoAlpha {
            isAutoAlpha = false
            autoAlphaLabel.textColor = .gray
        } else {
            isAutoAlpha = true
            autoAlphaLabel.textColor = .blue
            autoNumLabel.textColor = .gray
            isAutoNum = false
        }
    }

    // MARK: - Key Handling
    override func textWillChange(_ textInput: UITextInput?) {
        let proxy = textInput?.textInputProxy
        proxy?.textDidChange(self)
    }

    override func textDidChange(_ textInput: UITextInput?) {
        // This is called when a key is pressed.
        // We will override the default behavior by committing characters instantly.
    }
    
    // Override the method that gets called when a key is tapped
    override func didSelectKey() {
        super.didSelectKey()
        
        // If Auto Alpha or Auto Num is ON, we want to auto-send.
        // But iOS doesn't give us direct access to "which key" without a custom UI.
        // So we use a trick: We will use the standard keyboard but intercept 
        // the input and commit it immediately.
    }
}

// MARK: - Custom Input View (Simple Grid)
class SimpleKeyboardView: UIView {
    let keys = ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","1","2","3","4","5","6","7","8","9","0"]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupKeys()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupKeys() {
        let keyWidth = self.bounds.width / 4.0
        let keyHeight = self.bounds.height / 5.0
        
        for (index, char) in keys.enumerated() {
            let row = index / 4
            let col = index % 4
            
            let button = UIButton(type: .system)
            button.setTitle(char.uppercased(), for: .normal)
            button.frame = CGRect(x: CGFloat(col) * keyWidth, y: CGFloat(row) * keyHeight, width: keyWidth, height: keyHeight)
            button.backgroundColor = .white
            button.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
            
            self.addSubview(button)
        }
    }
    
    @objc private func keyTapped(_ sender: UIButton) {
        // Get the keyboard controller
        if let controller = self.window?.rootViewController as? KeyboardViewController {
            // Commit the character immediately
            let char = sender.currentTitle ?? ""
            
            // Insert text at current cursor position
            guard let textInput = controller.textDocumentProxy as? UITextDocumentProxy else { return }
            
            // Delete any selected text first
            if textInput.selectedTextRange != nil {
                textInput.deleteBackward()
            }
            
            // Insert the character
            textInput.insertText(char)
            
            // If Auto mode is on, we might want to trigger a "return" or just leave it.
            // The user wants "automatically send", which usually means commit.
            // iOS keyboards don't have a "send" button in all apps (like Notes).
            // So "sending" here means "typing and committing".
        }
    }
}
