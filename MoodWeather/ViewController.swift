//
//  ViewController.swift
//  MoodWeather
//
//  Created by kerem tegiz on 9.12.2025.
//

import UIKit
import CoreData

final class ViewController: UIViewController {
    private let weatherService = WeatherService()
    private let repository = MoodRepository()
    private var moods: [MoodItem] = []
    private var currentWeather: WeatherSnapshot?

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let weatherCard = UIView()
    private let tempLabel = UILabel()
    private let conditionLabel = UILabel()
    private let cityLabel = UILabel()
    private let iconBadge = PaddingLabel()
    private let statsStack = UIStackView()
    private let moodButtonsStack = UIStackView()
    private var selectedMood: MoodType = .happy
    private let noteField = UITextField()
    private let addButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let refreshControl = UIRefreshControl()
    private let soundToggle = UISwitch()
    private let gradientLayer = CAGradientLayer()
    private let cityField = UITextField()
    private let cityFetchButton = UIButton(type: .system)
    private let defaults = UserDefaults.standard
    private let cityDefaultsKey = "lastCity"

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MoodWeather"
        view.backgroundColor = .systemBackground
        setupLayout()
        loadWeather()
        reloadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }
}

private extension ViewController {
    func setupLayout() {
        gradientLayer.colors = [
            UIColor.systemBlue.withAlphaComponent(0.15).cgColor,
            UIColor.systemBackground.cgColor
        ]
        gradientLayer.locations = [0, 1]
        view.layer.insertSublayer(gradientLayer, at: 0)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 20

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

        contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
        contentStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
        contentStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
        contentStack.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -40)
        ])

        configureWeatherCard()
        configureMoodSelector()
        configureAddButton()
        configureTableView()
    }

    func configureWeatherCard() {
        weatherCard.layer.cornerRadius = 18
        weatherCard.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.85)
        weatherCard.layer.shadowColor = UIColor.black.cgColor
        weatherCard.layer.shadowOpacity = 0.08
        weatherCard.layer.shadowRadius = 12
        weatherCard.layer.shadowOffset = CGSize(width: 0, height: 6)
        weatherCard.translatesAutoresizingMaskIntoConstraints = false

        let header = UILabel()
        header.text = "Right now"
        header.font = .preferredFont(forTextStyle: .headline)

        tempLabel.font = .systemFont(ofSize: 42, weight: .bold)
        conditionLabel.font = .preferredFont(forTextStyle: .title3)
        conditionLabel.textColor = .secondaryLabel
        cityLabel.font = .preferredFont(forTextStyle: .headline)
        cityLabel.textColor = UIColor.systemBlue

        iconBadge.font = .preferredFont(forTextStyle: .headline)
        iconBadge.layer.cornerRadius = 10
        iconBadge.layer.masksToBounds = true
        iconBadge.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
        iconBadge.textColor = .systemBlue

        let topRow = UIStackView(arrangedSubviews: [tempLabel, iconBadge, UIView()])
        topRow.axis = .horizontal
        topRow.alignment = .center
        topRow.spacing = 12

        cityField.placeholder = "Enter city (e.g. Ankara)"
        cityField.borderStyle = .roundedRect
        cityField.autocorrectionType = .no
        cityField.autocapitalizationType = .words
        cityField.returnKeyType = .done
        cityField.delegate = self
        cityField.text = defaults.string(forKey: cityDefaultsKey) ?? "Ankara"

        cityFetchButton.setTitle("Update", for: .normal)
        cityFetchButton.addTarget(self, action: #selector(cityFetchTapped), for: .touchUpInside)
        let cityRow = UIStackView(arrangedSubviews: [cityField, cityFetchButton])
        cityRow.axis = .horizontal
        cityRow.spacing = 8
        cityRow.alignment = .fill
        cityRow.distribution = .fillProportionally
        cityFetchButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        cityFetchButton.setContentHuggingPriority(.required, for: .horizontal)

        statsStack.axis = .horizontal
        statsStack.alignment = .center
        statsStack.distribution = .equalSpacing
        statsStack.spacing = 12

        let stack = UIStackView(arrangedSubviews: [header, topRow, conditionLabel, cityLabel, cityRow, statsStack])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false

        weatherCard.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: weatherCard.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: weatherCard.bottomAnchor, constant: -16)
        ])

        contentStack.addArrangedSubview(weatherCard)
    }

    func configureMoodSelector() {
        moodButtonsStack.axis = .vertical
        moodButtonsStack.spacing = 8
        moodButtonsStack.alignment = .fill
        MoodType.allCases.forEach { mood in
            let button = UIButton(type: .system)
            button.setTitle("\(mood.emoji)  \(mood.rawValue)", for: .normal)
            button.contentHorizontalAlignment = .left
            button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
            button.layer.cornerRadius = 10
            button.tag = MoodType.allCases.firstIndex(of: mood) ?? 0
            button.addTarget(self, action: #selector(moodButtonTapped(_:)), for: .touchUpInside)
            styleMoodButton(button, selected: mood == selectedMood)
            moodButtonsStack.addArrangedSubview(button)
        }

        noteField.placeholder = "Add a short note (optional)"
        noteField.borderStyle = .roundedRect

        let soundRow = UIStackView(arrangedSubviews: [UILabel(text: "Sound on tap"), soundToggle])
        soundRow.axis = .horizontal
        soundRow.alignment = .center
        soundRow.distribution = .equalSpacing

        let stack = UIStackView(arrangedSubviews: [moodButtonsStack, noteField, soundRow])
        stack.axis = .vertical
        stack.spacing = 14

        let moodCard = UIView()
        moodCard.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.85)
        moodCard.layer.cornerRadius = 16
        moodCard.layer.shadowColor = UIColor.black.cgColor
        moodCard.layer.shadowOpacity = 0.06
        moodCard.layer.shadowRadius = 10
        moodCard.layer.shadowOffset = CGSize(width: 0, height: 4)
        stack.translatesAutoresizingMaskIntoConstraints = false
        moodCard.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: moodCard.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: moodCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: moodCard.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: moodCard.bottomAnchor, constant: -16)
        ])

        contentStack.addArrangedSubview(moodCard)
    }

    func configureAddButton() {
        addButton.setTitle("Add Mood Entry", for: .normal)
        addButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        addButton.backgroundColor = .systemBlue
        addButton.tintColor = .white
        addButton.layer.cornerRadius = 12
        addButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        addButton.addTarget(self, action: #selector(addMoodTapped), for: .touchUpInside)

        clearButton.setTitle("Clear All", for: .normal)
        clearButton.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        clearButton.tintColor = .systemRed
        clearButton.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)
        clearButton.layer.cornerRadius = 12
        clearButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 14, bottom: 10, right: 14)
        clearButton.addTarget(self, action: #selector(clearAllTapped), for: .touchUpInside)

        let buttonRow = UIStackView(arrangedSubviews: [addButton, clearButton])
        buttonRow.axis = .horizontal
        buttonRow.alignment = .fill
        buttonRow.spacing = 12
        buttonRow.distribution = .fillEqually

        let actionsCard = UIView()
        actionsCard.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.85)
        actionsCard.layer.cornerRadius = 16
        actionsCard.layer.shadowColor = UIColor.black.cgColor
        actionsCard.layer.shadowOpacity = 0.06
        actionsCard.layer.shadowRadius = 10
        actionsCard.layer.shadowOffset = CGSize(width: 0, height: 4)
        buttonRow.translatesAutoresizingMaskIntoConstraints = false
        actionsCard.addSubview(buttonRow)
        NSLayoutConstraint.activate([
            buttonRow.topAnchor.constraint(equalTo: actionsCard.topAnchor, constant: 12),
            buttonRow.leadingAnchor.constraint(equalTo: actionsCard.leadingAnchor, constant: 12),
            buttonRow.trailingAnchor.constraint(equalTo: actionsCard.trailingAnchor, constant: -12),
            buttonRow.bottomAnchor.constraint(equalTo: actionsCard.bottomAnchor, constant: -12)
        ])

        contentStack.addArrangedSubview(actionsCard)
    }

    func configureTableView() {
        tableView.register(MoodTableViewCell.self, forCellReuseIdentifier: MoodTableViewCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.layer.cornerRadius = 16
        tableView.clipsToBounds = true
        tableView.refreshControl = refreshControl
        tableView.backgroundColor = .clear
        refreshControl.addTarget(self, action: #selector(refreshTriggered), for: .valueChanged)
        contentStack.addArrangedSubview(tableView)
        tableView.heightAnchor.constraint(equalToConstant: 520).isActive = true

        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        tableView.addGestureRecognizer(longPress)
    }

    func reloadData() {
        moods = repository.fetchMoods()
        tableView.reloadData()
        updateMoodStats()
    }

    func loadWeather() {
        // Using built-in fallback API key; replace with your own if desired.
        let apiKey: String? = nil
        let city = cityField.text?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Ankara"
        weatherService.fetchWeather(city: city, apiKey: apiKey) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let snapshot):
                    self?.updateWeather(snapshot)
                    self?.defaults.set(city, forKey: self?.cityDefaultsKey ?? "lastCity")
                case .failure:
                    if let stub = self?.weatherService.loadStubbedWeather() {
                        self?.updateWeather(stub)
                    } else {
                        self?.showWeatherUnavailable()
                    }
                }
            }
        }
    }

    func updateWeather(_ snapshot: WeatherSnapshot) {
        currentWeather = snapshot
        tempLabel.text = "\(Int(snapshot.temperature))°C"
        conditionLabel.text = snapshot.condition
        cityLabel.text = snapshot.city
        iconBadge.text = snapshot.icon
    }

    func showWeatherUnavailable() {
        tempLabel.text = "—"
        conditionLabel.text = "Unable to load weather"
        cityLabel.text = "Check connection"
        iconBadge.text = "!"
    }

    @objc func cityFetchTapped() {
        loadWeather()
    }

    func updateMoodStats() {
        statsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let count = UILabel()
        count.text = "Entries: \(moods.count)"
        count.font = .preferredFont(forTextStyle: .footnote)
        count.textColor = .secondaryLabel

        let last = UILabel()
        if let recent = moods.first {
            last.text = "Last: \(recent.type.emoji) \(recent.createdAt.formatted(date: .numeric, time: .shortened))"
        } else {
            last.text = "Last: —"
        }
        last.font = .preferredFont(forTextStyle: .footnote)
        last.textColor = .secondaryLabel

        statsStack.addArrangedSubview(count)
        statsStack.addArrangedSubview(last)
    }

    @objc func addMoodTapped() {
        let type = selectedMood
        let note = noteField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        repository.addMood(type: type, note: note, weather: currentWeather)
        noteField.text = nil
        if soundToggle.isOn {
            SoundPlayer.shared.play(for: type)
        }
        reloadData()
    }

    @objc func refreshTriggered() {
        loadWeather()
        refreshControl.endRefreshing()
    }

    @objc func clearAllTapped() {
        repository.deleteAll()
        reloadData()
    }

    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        let point = gesture.location(in: tableView)
        if let indexPath = tableView.indexPathForRow(at: point) {
            let mood = moods[indexPath.row]
            SoundPlayer.shared.play(for: mood.type)
        }
    }

    func styleMoodButton(_ button: UIButton, selected: Bool) {
        button.backgroundColor = selected ? UIColor.systemBlue.withAlphaComponent(0.15) : UIColor.secondarySystemBackground
        button.tintColor = selected ? .systemBlue : .label
        button.setTitleColor(button.tintColor, for: .normal)
        button.contentEdgeInsets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
        button.layer.borderColor = (selected ? UIColor.systemBlue : UIColor.clear).cgColor
        button.layer.borderWidth = selected ? 1.0 : 0.0
    }

    @objc func moodButtonTapped(_ sender: UIButton) {
        guard let mood = MoodType.allCases[safe: sender.tag] else { return }
        selectedMood = mood
        for case let button as UIButton in moodButtonsStack.arrangedSubviews {
            guard let moodItem = MoodType.allCases[safe: button.tag] else { continue }
            styleMoodButton(button, selected: moodItem == selectedMood)
        }
    }
}

extension ViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        moods.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MoodTableViewCell.reuseID, for: indexPath) as? MoodTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(with: moods[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            guard let self else { return }
            let id = moods[indexPath.row].id
            repository.deleteMood(id: id)
            reloadData()
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

extension ViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == cityField {
            textField.resignFirstResponder()
            loadWeather()
            return false
        }
        return true
    }
}

private extension UILabel {
    convenience init(text: String) {
        self.init(frame: .zero)
        self.text = text
    }
}

