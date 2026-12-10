// Copyright The OpenTelemetry Authors
// SPDX-License-Identifier: Apache-2.0
package kafka

import "github.com/IBM/sarama"

// HeaderCarrier lets a trace propagator read and write the headers of a Kafka message.
type HeaderCarrier struct {
	Msg *sarama.ProducerMessage
}

// Get returns the value of the header key, or "" when the message has none.
func (c HeaderCarrier) Get(key string) string {
	for _, h := range c.Msg.Headers {
		if string(h.Key) == key {
			return string(h.Value)
		}
	}
	return ""
}

// Set sets the header key, replacing any header of the same name.
func (c HeaderCarrier) Set(key, value string) {
	for i, h := range c.Msg.Headers {
		if string(h.Key) == key {
			c.Msg.Headers[i].Value = []byte(value)
			return
		}
	}
	c.Msg.Headers = append(c.Msg.Headers, sarama.RecordHeader{Key: []byte(key), Value: []byte(value)})
}

// Keys lists the header names.
func (c HeaderCarrier) Keys() []string {
	keys := make([]string, 0, len(c.Msg.Headers))
	for _, h := range c.Msg.Headers {
		keys = append(keys, string(h.Key))
	}
	return keys
}
