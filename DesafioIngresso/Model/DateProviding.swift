//
//  DateProviding.swift
//  DesafioIngresso
//
//  “Relógio” injetável para o filtro “Este mês” ficar testável e independente do fuso do dispositivo.

import Foundation

protocol DateProviding {
    func now() -> Date
}

struct SystemDateProvider: DateProviding {
    func now() -> Date { Date() }
}
