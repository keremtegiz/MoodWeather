import UIKit

final class MoodTableViewCell: UITableViewCell {
    static let reuseID = "MoodTableViewCell"

    private let container = UIStackView()
    private let emojiLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let badgeLabel = PaddingLabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    func configure(with item: MoodItem) {
        emojiLabel.text = item.type.emoji
        titleLabel.text = "\(item.type.rawValue) · \(item.createdAt.formatted(date: .abbreviated, time: .shortened))"
        if let weather = item.weather {
            subtitleLabel.text = "\(weather.city) • \(Int(weather.temperature))°C • \(weather.condition)"
            badgeLabel.text = weather.icon
        } else {
            subtitleLabel.text = item.note.isEmpty ? "No note" : item.note
            badgeLabel.text = "—"
        }
        badgeLabel.backgroundColor = item.type.accentColor.withAlphaComponent(0.2)
        badgeLabel.textColor = item.type.accentColor
    }
}

private extension MoodTableViewCell {
    func setup() {
        selectionStyle = .none
        container.axis = .vertical
        container.spacing = 4
        container.translatesAutoresizingMaskIntoConstraints = false

        emojiLabel.font = .systemFont(ofSize: 28)

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = .secondaryLabel

        badgeLabel.font = .preferredFont(forTextStyle: .footnote)
        badgeLabel.layer.cornerRadius = 6
        badgeLabel.layer.masksToBounds = true

        let header = UIStackView(arrangedSubviews: [emojiLabel, titleLabel, UIView()])
        header.axis = .horizontal
        header.alignment = .center
        header.spacing = 8

        container.addArrangedSubview(header)
        container.addArrangedSubview(subtitleLabel)
        container.addArrangedSubview(badgeLabel)
        contentView.addSubview(container)

        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
}

final class PaddingLabel: UILabel {
    var insets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right,
                      height: size.height + insets.top + insets.bottom)
    }
}

